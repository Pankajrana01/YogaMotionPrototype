//
//  RootView.swift
//  YogaMotionPrototype
//
//  Created by Pankaj Rana on 11/09/26.
//

import SwiftUI

struct RootView: View {

    @State private var showHome = false

    var body: some View {
        ZStack {

            if showHome {

                YogaHomeView()
                    .transition(
                        .opacity
                        .combined(
                            with:
                                .scale(
                                    scale: 1.02
                                )
                        )
                    )

            } else {

                YogaSplashView {

                    withAnimation(
                        .easeInOut(
                            duration: 0.45
                        )
                    ) {
                        showHome = true
                    }
                }
            }
        }
    }
}
