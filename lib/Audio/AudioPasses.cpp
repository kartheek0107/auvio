#include "Audio/AudioPasses.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/IR/BuiltinAttributes.h"
#include "mlir/IR/PatternMatch.h"
#include "mlir/Dialect/Math/IR/Math.h"
#include "mlir/Rewrite/FrozenRewritePatternSet.h"
#include "mlir/Transforms/GreedyPatternRewriteDriver.h"

namespace mlir::audio {
#define GEN_PASS_DEF_AUDIOLOWERGAIN
#define GEN_PASS_DEF_AUDIOLOWERMAGNITUDEDB
#include "Audio/AudioPasses.h.inc"

namespace {

class LowerGainOp : public OpRewritePattern<GainOp> {
public:
  using OpRewritePattern<GainOp>::OpRewritePattern;

  LogicalResult matchAndRewrite(GainOp op, PatternRewriter &rewriter) const final {
    auto inputType = llvm::cast<VectorType>(op.getInput().getType());

    auto gainBlock = DenseElementsAttr::get(inputType, op.getGainAttr());
    auto gainValue = rewriter.create<arith::ConstantOp>(op.getLoc(), gainBlock);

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


class LowerMagnitude
    : public OpRewritePattern<QuaternionMagnitudeDbOp>{

  public:
      using OpRewritePattern<QuaternionMagnitudeDbOp>::OpRewritePattern;

      LogicalResult matchAndRewrite(QuaternionMagnitudeDbOp op, PatternRewriter &rewriter) const final {
        auto loc = op.getLoc();
        auto type = llvm::cast<VectorType>(op.getW().getType());

        //square each component
        auto ww = rewriter.create<arith::MulFOp>(loc, op.getW(), op.getW());
        auto xx = rewriter.create<arith::MulFOp>(loc, op.getX(), op.getX());
        auto yy = rewriter.create<arith::MulFOp>(loc, op.getY(), op.getY());
        auto zz = rewriter.create<arith::MulFOp>(loc, op.getZ(), op.getZ());

        //add the squares nd taking sqrt
        auto wx = rewriter.create<arith::AddFOp>(loc, ww, xx);
        auto wxy = rewriter.create<arith::AddFOp>(loc, wx, yy);
        auto sum = rewriter.create<arith::AddFOp>(loc, wxy, zz);
        auto norm = rewriter.create<math::SqrtOp>(loc, sum);

        //vector constants
        auto epsilonAttr = DenseElementsAttr::get(type, rewriter.getF64FloatAttr(1e-12));
        auto twentyAttr = DenseElementsAttr::get(type, rewriter.getF64FloatAttr(20.0));

        auto epsilon = rewriter.create<arith::ConstantOp>(loc, epsilonAttr);
        auto twenty = rewriter.create<arith::ConstantOp>(loc, twentyAttr);

        // 20 * log10(norm + eps); ref = 1.0 
        auto adjusted = rewriter.create<arith::AddFOp>(loc, norm, epsilon);
        auto logarithm = rewriter.create<math::Log10Op>(loc, adjusted);

        rewriter.replaceOpWithNewOp<arith::MulFOp>(
            op, logarithm, twenty);
        return success();
      }
};

class AudioLowerMagnitudeDb : public impl::AudioLowerMagnitudeDbBase<AudioLowerMagnitudeDb>{
public:
  using impl::AudioLowerMagnitudeDbBase<AudioLowerMagnitudeDb>::AudioLowerMagnitudeDbBase;

  void runOnOperation() final{
    RewritePatternSet Patterns(&getContext());
    Patterns.add<LowerMagnitude>(&getContext());

    if (failed(applyPatternsGreedily(getOperation(),std::move(Patterns))))
      signalPassFailure();
  }
};
} // namespace
} // namespace mlir::audio