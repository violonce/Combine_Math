//
//  StartView.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import SwiftUI

struct StartView: View {

    @EnvironmentObject private var coordinator: Coordinator

    var body: some View {
        VStack(spacing: 20) {

            Text("Programming Challenges")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Button {
                coordinator.show(.sequences)
            } label: {
                Text("Sequences")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button {
                coordinator.show(.cities)
            } label: {
                Text("Cities")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button {
                coordinator.show(.factorial)
            } label: {
                Text("Factorial")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .navigationTitle("Home")
    }
}

#Preview {
    StartView()
}
