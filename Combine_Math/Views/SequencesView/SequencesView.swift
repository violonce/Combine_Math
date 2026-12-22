//
//  SequencesView.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import SwiftUI

struct SequencesView: View {

    @State private var viewModel = SequencesViewModel()

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(alignment: .leading, spacing: 20) {

            VStack(alignment: .leading, spacing: 8) {
                Text("Parentheses Sequence")

                TextField("Enter parentheses", text: $viewModel.parenthesesSequence)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Number of Pairs (N)")

                TextField("Enter number of pairs", text: $viewModel.pairsInput)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Result")

                Text(viewModel.result)
                    .font(.title)
                    .textSelection(.enabled)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Sequences")
    }
}
