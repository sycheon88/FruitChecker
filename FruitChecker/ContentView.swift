//
//  ContentView.swift
//  FruitChecker
//
//  Created by sycheon on 8/29/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var cameraManager = CameraManager()
    @State private var brixValue: String = ""
    @State private var showingBrixResult = false
    @State private var isFlashAnimating = false

    var body: some View {
        ZStack {
            // 배경
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 타이틀
                Text("스마트 당도 체크")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 60)
                    .padding(.bottom, 30)

                Spacer()

                // 카메라 뷰
                ZStack {
                    Color.white
                    CameraPreview(cameraManager: cameraManager)
                        .aspectRatio(4/3, contentMode: .fit)


                    // QR코드 스타일 가이드 프레임
                    Rectangle()
                        .fill(Color.clear)
                        .frame(width: 200, height: 200)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.green, lineWidth: 3)
                        )

                    // 모서리 가이드
                    VStack {
                        HStack {
                            CornerGuide()
                            Spacer()
                            CornerGuide()
                                .rotationEffect(.degrees(90))
                        }
                        Spacer()
                        HStack {
                            CornerGuide()
                                .rotationEffect(.degrees(-90))
                            Spacer()
                            CornerGuide()
                                .rotationEffect(.degrees(180))
                        }
                    }
                    .frame(width: 200, height: 200)

                    // 플래시 애니메이션
                    if isFlashAnimating {
                        Color.white
                            .opacity(0.8)
                            .cornerRadius(20)
                            .padding(.horizontal, 30)
                            .animation(.easeInOut(duration: 0.2), value: isFlashAnimating)
                    }
                }

                Spacer()

                // 당도 결과 표시
                if showingBrixResult {
                    VStack(spacing: 10) {
                        Text("측정 완료")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.green)

                        Text(brixValue)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 20)
                    }
                    .padding(.bottom, 30)
                    .transition(.scale.combined(with: .opacity))
                }

                // 촬영 버튼
                Button(action: {
                    capturePhoto()
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 80, height: 80)

                        Circle()
                            .stroke(Color.gray, lineWidth: 3)
                            .frame(width: 90, height: 90)

                        if cameraManager.isCapturing {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .black))
                        }
                    }
                }
                .disabled(cameraManager.isCapturing)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            cameraManager.requestPermission()
        }
    }

    private func capturePhoto() {
        // 플래시 애니메이션
        withAnimation {
            isFlashAnimating = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation {
                isFlashAnimating = false
            }
        }

        // 촬영 시뮬레이션
        cameraManager.capturePhoto()

        // 1초 후 당도 측정 결과 표시
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            let randomBrix = Double.random(in: 7.0...9.0)
            brixValue = String(format: "%.1fBrix", randomBrix)

            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                showingBrixResult = true
            }
        }
    }

    private func resetMeasurement() {
        withAnimation {
            showingBrixResult = false
            brixValue = ""
        }
    }
}


struct CornerGuide: View {
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 20))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 20, y: 0))
        }
        .stroke(Color.green, lineWidth: 2)
        .frame(width: 20, height: 20)
    }
}

struct CameraPreview: UIViewRepresentable {
    let cameraManager: CameraManager

    func makeUIView(context: Context) -> UIView {
        let view = UIView()

        if let previewLayer = cameraManager.previewLayer {
            previewLayer.frame = view.bounds
            previewLayer.videoGravity = .resizeAspectFill
            view.layer.addSublayer(previewLayer)
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewLayer = cameraManager.previewLayer {
            previewLayer.frame = uiView.bounds
        }
    }

}

#Preview {
    ContentView()
}
