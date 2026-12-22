//
//  CitiesView.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import SwiftUI

struct CitiesView: View {

    @State private var viewModel = CitiesViewModel()

    var body: some View {
        VStack(spacing: 24) {
            switch viewModel.loadingState {
            case .idle, .loading:
                ProgressView("Loading cities...")

            case .loaded:
                citySelection

                Button("Find Shortest Path") {
                    viewModel.findShortestPath()
                }
                .buttonStyle(.borderedProminent)

                resultSection
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Cities")
        .task {
            viewModel.loadCities()
        }
    }

    private var citySelection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Source City")
                    .font(.headline)

                Picker("Source City", selection: $viewModel.selectedSource) {
                    ForEach(viewModel.cities) { city in
                        Text(city.name).tag(city.name)
                    }
                }
                .pickerStyle(.menu)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Destination City")
                    .font(.headline)

                Picker(
                    "Destination City",
                    selection: $viewModel.selectedDestination
                ) {
                    ForEach(viewModel.cities) { city in
                        Text(city.name).tag(city.name)
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }

    private var resultSection: some View {
        VStack(spacing: 12) {
            Text("Minimum Transportation Cost")
                .font(.headline)

            Text(viewModel.pathResult)
                .font(.largeTitle)
                .bold()

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
