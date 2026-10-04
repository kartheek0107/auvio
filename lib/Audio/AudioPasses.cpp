#include "Audio/AudioPasses.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/IR/BuiltinAttributes.h"
#include "mlir/IR/PatternMatch.h"
#include "mlir/Rewrite/FrozenRewritePatternSet.h"
#include "mlir/Transforms/GreedyPatternRewriteDriver.h"

namespace mlir::audio {
#define GEN_PASS_DEF_AUDIOLOWERGAIN
#include "Audio/AudioPasses.h.inc"

namespace {

class LowerGainOp : public OpRewritePattern<GainOp> {
public:
  using OpRewritePattern<GainOp>::OpRewritePattern;

  LogicalResult matchAndRewrite(GainOp op,
                                PatternRewriter &rewriter) const final {
    auto inputType = llvm::cast<VectorType>(op.getInput().getType());

    auto gainBlock = DenseElementsAttr::get(inputType, op.getGainAttr());
    auto gainValue =
        rewriter.create<arith::ConstantOp>(op.getLoc(), gainBlock);

    rewriter.replaceOpWithNewOp<arith::MulFOp>(
        op, op.getInput(), gainValue);
    return success();
  }
};

class AudioLowerGain : public impl::AudioLowerGainBase<AudioLowerGain> {
public:
  using impl::AudioLowerGainBase<AudioLowerGain>::AudioLowerGainBase;

  void runOnOperation() final {
    RewritePatternSet patterns(&getContext());
    patterns.add<LowerGainOp>(&getContext());

    if (failed(applyPatternsGreedily(getOperation(),
                                     std::move(patterns))))
      signalPassFailure();
  }
};
} // namespace
} // namespace mlir::audio