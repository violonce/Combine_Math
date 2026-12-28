import Combine
import XCTest
@testable import Combine_Math

@MainActor
final class CombineMathTests: XCTestCase {

    // Collects values from a publisher that completes synchronously.
    private func values<P: Publisher>(_ publisher: P) -> [P.Output] {
        var output: [P.Output] = []
        _ = publisher.sink(receiveCompletion: { _ in }, receiveValue: { output.append($0) })
        return output
    }

    private func catalan(_ input: String) -> String? {
        values(ParenthesesService().calculate(input: ParenthesesInput(pairs: input))).first?.count
    }

    func testCatalanNumbers() {
        let expected = ["0": "1", "1": "1", "2": "2", "3": "5", "10": "16796",
                        "40": "2622127042276492108820"]
        for (input, count) in expected {
            XCTAssertEqual(catalan(input), count, "N = \(input)")
        }
    }

    func testInvalidParenthesesInput() {
        for input in ["", "-1", "abc", "1.5"] {
            XCTAssertNil(catalan(input), "input: \(input)")
        }
    }

    func testShortestPaths() {
        let cases = [("gdansk", "warszawa", 3), ("bydgoszcz", "warszawa", 2), ("torun", "torun", 0)]
        for (source, destination, cost) in cases {
            let publisher = CitiesService().findShortestPath(
                cities: MockCities.response,
                request: PathRequest(source: source, destination: destination)
            )
            XCTAssertEqual(values(publisher).first?.cost, cost, "\(source) -> \(destination)")
        }
    }

    func testFactorialDigitSum() {
        let last = values(FactorialService().calculate(upTo: 100)).last
        XCTAssertEqual(last?.number, 100)
        XCTAssertEqual(last?.value.compactMap(\.wholeNumberValue).reduce(0, +), 648)
    }

    // Regression: clearing the field must not refill it with "0".
    func testEmptyInputStaysEmpty() async throws {
        let viewModel = SequencesViewModel()
        viewModel.pairsInput = ""
        try await Task.sleep(for: .seconds(4.5))
        XCTAssertEqual(viewModel.pairsInput, "")
        XCTAssertEqual(viewModel.result, "—")
    }

    func testZeroPairsInViewModel() async throws {
        let viewModel = SequencesViewModel()
        viewModel.pairsInput = "0"
        try await Task.sleep(for: .seconds(3))
        XCTAssertEqual(viewModel.result, "1")
    }

    func testFactorialViewModelClearsResultOnInvalidInput() {
        let viewModel = FactorialViewModel()
        for input in ["", "abc", "-5", "101"] {
            viewModel.input = "5"
            viewModel.calculate()
            XCTAssertEqual(viewModel.factorial, "120")
            XCTAssertEqual(viewModel.digitSum, "3")
            XCTAssertNil(viewModel.errorMessage)

            viewModel.input = input
            viewModel.calculate()
            XCTAssertEqual(viewModel.factorial, "—", "input: \(input)")
            XCTAssertEqual(viewModel.digitSum, "—", "input: \(input)")
            XCTAssertEqual(viewModel.input, input)
            XCTAssertNotNil(viewModel.errorMessage)
        }
    }

    func testFactorialViewModelAcceptsUpperLimit() {
        let viewModel = FactorialViewModel()
        viewModel.input = "100"
        viewModel.calculate()
        XCTAssertEqual(viewModel.digitSum, "648")
        XCTAssertNil(viewModel.errorMessage)
    }
}
