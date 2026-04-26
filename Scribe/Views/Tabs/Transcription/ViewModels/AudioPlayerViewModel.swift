//
//  TranscriptionViewModel.swift
//  Scribe
//
//  Created by Tiago Prestes on 30/03/26.
//


import AVFoundation
import Combine
import SwiftUI

@Observable
class AudioPlayerViewModel {
    var isPlaying: Bool = false
    var progress: Double = 0.0 // 0 to 1
    var duration: TimeInterval = 0.0
    var currentTime: TimeInterval = 0.0
    var isFileLoaded: Bool {
        audioData == nil
    }
    
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    private var audioData: Data?
    
    func loadAudio(data: Data) {
        audioData = data
        do {
            audioPlayer = try AVAudioPlayer(data: data)
            duration = audioPlayer?.duration ?? 0.0
            currentTime = 0.0
            progress = 0.0
            audioPlayer?.prepareToPlay()
        } catch {
            print("Failed to load audio: \(error)")
        }
    }
    
    func playPause() {
        guard let player = audioPlayer else { return }
        if player.isPlaying {
            player.pause()
            stopTimer()
            isPlaying = false
        } else {
            player.play()
            startTimer()
            isPlaying = true
        }
    }
    
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateProgress()
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateProgress() {
        guard let player = audioPlayer else { return }
        currentTime = player.currentTime
        duration = player.duration
        if duration > 0 {
            progress = player.currentTime / duration
        } else {
            progress = 0.0
        }
        if player.currentTime >= player.duration {
            isPlaying = false
            stopTimer()
        }
    }
    
    func seek(to progress: Double) {
        guard let player = audioPlayer, duration > 0 else { return }
        let newTime = duration * progress
        player.currentTime = newTime
        currentTime = newTime
        self.progress = progress
        if isPlaying {
            player.play()
        }
    }
    
    func seekTo(time: Double) {
        guard let player = audioPlayer else { return }
        player.currentTime = time
        currentTime = time
        if isPlaying {
            player.play()
        }
        updateProgress()
    }
    
    deinit {
        stopTimer()
    }
}
