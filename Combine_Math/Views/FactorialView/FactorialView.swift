//
//  FactorialView.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import SwiftUI

// View is responsible only for displaying data and forwarding user actions.
// It does not contain calculation logic or business rules.
struct FactorialView: View {
    @State private var viewModel = FactorialViewModel()

    var body: some View {
        // Long factorials need scrolling.
        ScrollView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Number")
                    TextField("Enter number", text: $viewModel.input)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                }

                Button("Calculate") {
                    viewModel.calculate()
                }
                .buttonStyle(.borderedProminent)

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Factorial")
                    Text(viewModel.factorial)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Sum of Digits")
                    Text(viewModel.digitSum)
                        .font(.title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
        }
        .navigationTitle("Factorial")
    }
}
