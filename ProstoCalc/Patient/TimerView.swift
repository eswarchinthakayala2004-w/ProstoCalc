import SwiftUI
import Combine
import AVFoundation

struct TimerView: View {
    let exercise: Exercise
    let patientId: Int
    @Environment(\.dismiss) var dismiss
    @State private var timeLeft: Int
    @State private var isRunning = false
    @State private var showingSuccess = false
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(exercise: Exercise, patientId: Int) {
        self.exercise = exercise
        self.patientId = patientId
        _timeLeft = State(initialValue: exercise.durationSeconds)
    }
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: isRunning)
            Color.white.opacity(0.4).ignoresSafeArea()
            
            if showingSuccess {
                SuccessAnimationView {
                    dismiss()
                }
            } else {
                VStack(spacing: 40) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        Spacer()
                        Text("Exercise in Progress")
                            .font(.system(size: 16, weight: .bold))
                        Spacer()
                        Spacer().frame(width: 20)
                    }
                    .padding()
                    
                    Text(exercise.name)
                        .font(.system(size: 28, weight: .black))
                    
                    // Timer Circle
                    ZStack {
                        Circle()
                            .stroke(Color.blue.opacity(0.1), lineWidth: 15)
                        
                        Circle()
                            .trim(from: 0, to: CGFloat(timeLeft) / CGFloat(exercise.durationSeconds))
                            .stroke(Color.blue, style: StrokeStyle(lineWidth: 15, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1.0), value: timeLeft)
                        
                        VStack(spacing: 5) {
                            Text("\(timeLeft)")
                                .font(.system(size: 80, weight: .black, design: .rounded))
                            Text("SECONDS")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(width: 260, height: 260)
                    
                    VStack(spacing: 20) {
                        Text("INSTRUCTION")
                            .font(.system(size: 12, weight: .black))
                            .foregroundColor(.blue)
                        
                        Text(exercise.instruction)
                            .font(.system(size: 18, weight: .medium))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    
                    Spacer()
                    
                    // Controls
                    HStack(spacing: 30) {
                        Button(action: { isRunning.toggle() }) {
                            Image(systemName: isRunning ? "pause.fill" : "play.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                                .frame(width: 80, height: 80)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(color: .blue.opacity(0.3), radius: 10)
                        }
                        
                        Button(action: { dismiss() }) {
                            Text("Stop")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.red)
                                .frame(width: 120, height: 60)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(30)
                        }
                    }
                    .padding(.bottom, 50)
                }
            }
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }
            if timeLeft > 0 {
                timeLeft -= 1
            } else {
                isRunning = false
                completeExercise()
            }
        }
        .onAppear {
            isRunning = true
        }
    }
    
    private func completeExercise() {
        Task {
            // Log to backend
            await ExerciseService.shared.logExerciseCompletion(
                userId: patientId,
                exerciseId: exercise.id,
                duration: exercise.durationSeconds,
                reps: exercise.reps
            )
            
            // Play success sound
            AudioServicesPlaySystemSound(1407) // System success sound
            
            withAnimation(.spring()) {
                showingSuccess = true
            }
        }
    }
}

struct SuccessAnimationView: View {
    var onDone: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            ZStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white)
            }
            .scaleEffect(1.0)
            
            Text("Clinical Protocol Met".uppercased())
                .font(.system(size: 11, weight: .black))
                .tracking(2)
                .foregroundColor(.green)
            
            Text("Great Job!")
                .font(.system(size: 32, weight: .black))
            
            Text("You've completed this exercise for today.")
                .font(.system(size: 18))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: onDone) {
                Text("Continue")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .background(Color.blue)
                    .cornerRadius(30)
            }
            .padding(.horizontal, 40)
            .padding(.top, 20)
        }
    }
}
