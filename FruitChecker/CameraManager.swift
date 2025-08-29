//
//  CameraManager.swift
//  FruitChecker
//
//  Created by sycheon on 8/29/25.
//

import Foundation
import AVFoundation
import Combine

class CameraManager: ObservableObject {
    @Published var isCapturing = false

    private var captureSession: AVCaptureSession?
    var previewLayer: AVCaptureVideoPreviewLayer?

    init() {
        setupCamera()
    }

    private func setupCamera() {
        captureSession = AVCaptureSession()

        guard let captureSession = captureSession else { return }

        captureSession.beginConfiguration()

        // 카메라 입력 설정
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            print("카메라를 찾을 수 없습니다.")
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: camera)
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }
        } catch {
            print("카메라 입력 오류: \(error)")
            return
        }

        captureSession.commitConfiguration()

        // 미리보기 레이어 설정
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer?.videoGravity = .resizeAspectFill

        DispatchQueue.global(qos: .background).async {
            captureSession.startRunning()
        }
    }

    func requestPermission() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            if !granted {
                print("카메라 권한이 거부되었습니다.")
            }
        }
    }

    func capturePhoto() {
        DispatchQueue.main.async {
            self.isCapturing = true
        }

        // 촬영 시뮬레이션 (실제로는 여기서 사진을 캡처하고 ML 모델로 당도를 분석할 수 있습니다)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isCapturing = false
        }
    }

}
