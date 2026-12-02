import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/insights/domain/halving_cycle.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/domain/price_scenario.dart';

void main() {
  group('MarketContext.percentChange', () {
    test('measures the move from the stored close to the live price', () {
      expect(MarketContext.percentChange(110, 100), closeTo(10, 0.0001));
      expect(MarketContext.percentChange(90, 100), closeTo(-10, 0.0001));
    });

    test('reports nothing when either side is unknown', () {
      expect(MarketContext.percentChange(null, 100), isNull);
      expect(MarketContext.percentChange(100, null), isNull);
    });

    test('treats a zero close as unavailable instead of infinite', () {
      expect(MarketContext.percentChange(100, 0), isNull);
    });

    test('is empty when no window could be compared', () {
      const context = MarketContext();
      expect(context.isEmpty, isTrue);

      final measured = MarketContext.fromPrices(
        current: 120,
        sevenDaysAgo: 100,
      );
      expect(measured.isEmpty, isFalse);
      expect(measured.sevenDays, closeTo(20, 0.0001));
      expect(measured.thirtyDays, isNull);
      expect(measured.oneYear, isNull);
    });
  });

  group('ScenarioRange', () {
    test('always contains the current price', () {
      final range = ScenarioRange.around(currentPrice: 100000);
      expect(range.min, lessThan(100000));
      expect(range.max, greaterThan(100000));
      expect(range.fractionOf(100000), inInclusiveRange(0, 1));
    });

    test('keeps the break-even price of an underwater portfolio reachable', () {
      // Average cost far above today's price: the slider must still be able to
      // reach the price at which the holdings would break even.
      final range = ScenarioRange.around(
        currentPrice: 20000,
        averageCost: 90000,
      );
      expect(range.max, greaterThan(90000));
      expect(range.min, lessThan(20000));
    });

    test('maps slider positions back to prices', () {
      final range = ScenarioRange.around(
        currentPrice: 100000,
        averageCost: 50000,
      );
      expect(range.priceAt(0), range.min);
      expect(range.priceAt(1), range.max);
      expect(range.fractionOf(range.priceAt(0.5)), closeTo(0.5, 0.0001));
    });

    test('clamps prices outside the window', () {
      final range = ScenarioRange.around(currentPrice: 100000);
      expect(range.clamp(1), range.min);
      expect(range.clamp(10000000), range.max);
    });

    test('survives a portfolio with no price yet', () {
      final range = ScenarioRange.around(currentPrice: 0);
      expect(range.max, greaterThan(range.min));
      expect(range.min, greaterThan(0));
    });
  });

  group('PriceScenario', () {
    const scenario = PriceScenario(holdings: 0.5, netInvested: 20000);

    test('values the holdings at a hypothetical price', () {
      expect(scenario.valueAt(60000), 30000);
      expect(scenario.resultAt(60000), 10000);
      expect(scenario.resultPercentageAt(60000), closeTo(50, 0.0001));
    });

    test('reports a loss below the invested amount', () {
      expect(scenario.resultAt(30000), -5000);
      expect(scenario.resultPercentageAt(30000), closeTo(-25, 0.0001));
    });

    test('names the break-even price', () {
      expect(scenario.breakEvenPrice, 40000);
    });

    test('has no ratio or break-even without holdings or money in', () {
      expect(
        const PriceScenario(
          holdings: 0.5,
          netInvested: 0,
        ).resultPercentageAt(60000),
        isNull,
      );
      expect(
        const PriceScenario(holdings: 0, netInvested: 20000).breakEvenPrice,
        isNull,
      );
    });
  });

  group('HalvingCycle', () {
    test('lists every halving in order, ending with the estimate', () {
      expect(HalvingCycle.schedule, hasLength(5));
      expect(HalvingCycle.completed, hasLength(4));
      expect(HalvingCycle.next.estimated, isTrue);

      final blocks = HalvingCycle.schedule
          .map((halving) => halving.blockHeight)
          .toList();
      for (var i = 1; i < blocks.length; i++) {
        expect(blocks[i] - blocks[i - 1], HalvingCycle.intervalBlocks);
      }
    });

    test('each epoch starts where the previous one ended', () {
      for (var i = 1; i < HalvingCycle.schedule.length; i++) {
        expect(
          HalvingCycle.schedule[i].rewardBefore,
          HalvingCycle.schedule[i - 1].rewardAfter,
        );
      }
    });

    test('the completed halvings carry their real dates', () {
      expect(HalvingCycle.completed.first.date, DateTime.utc(2012, 11, 28));
      expect(HalvingCycle.completed.last.date, DateTime.utc(2024, 4, 20));
      expect(HalvingCycle.completed.last.rewardAfter, 3.125);
    });

    test('the year-later price date lands twelve months on', () {
      final halving = HalvingCycle.completed.last;
      expect(halving.oneYearLater, DateTime.utc(2025, 4, 20));
    });
  });
}
