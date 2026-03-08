import Charts
import SwiftUI

@MainActor @Observable
final class ContentViewModel {
    var currentParticipantId: ParticipantId?
    var participants: [Participant]

    var sessionLength: Duration = .seconds(5)
    var secondsLeft: Duration = .seconds(5) {
        didSet {
            if secondsLeft == .zero {
                advance()
                stop()
            }
        }
    }

    init() {
        let participants = [
            Participant(id: UUID(), name: "Alice"),
            Participant(id: UUID(), name: "Bob"),
        ]

        self.participants = participants
    }

    func addButtonPressed() {
        participants.append(Participant(id: UUID(), name: ""))
    }

    func minusButtonPressed(selection: ParticipantId?) {
        guard let selection else { return }

        guard let index = participants.firstIndex(where: { $0.id == selection }) else { return }

        participants.remove(at: index)
    }

    private func advance() {
        defer {
            secondsLeft = sessionLength
        }

        guard let currentParticipantId else {
            return
        }

        guard let participantIndex = participants.firstIndex(where: { $0.id == currentParticipantId }) else {
            self.currentParticipantId = participants.first?.id
            return
        }

        let nextParticipantIndex = participants.index(after: participantIndex)

        guard participants.indices.contains(nextParticipantIndex) else {
            self.currentParticipantId = participants.first?.id
            return
        }

        self.currentParticipantId = participants[nextParticipantIndex].id
    }

    private var runTask: Task<Void, Never>?
    private func start() {
        guard runTask == nil else { return }

        guard !participants.isEmpty else {
            return
        }

        if currentParticipantId == nil {
            currentParticipantId = participants.first!.id
        } else if !participants.map(\.id).contains(currentParticipantId) {
            currentParticipantId = participants.first!.id
        }

        runTask = Task {
            while secondsLeft > .zero {
                try? await Task.sleep(for: .seconds(1))

                guard !Task.isCancelled else { return }

                withAnimation {
                    secondsLeft = .seconds(secondsLeft.components.seconds-1)
                }
            }
        }
    }

    private func stop() {
        runTask?.cancel()
        runTask = nil
    }

    func playButtonPressed() {
        start()
    }

    func pauseButtonPressed() {
        stop()
    }
}

struct ContentView: View {
    @Bindable var viewModel: ContentViewModel
    @State private var selection: ParticipantId?

    var body: some View {
        HStack {
            VStack {
                Spacer()

                Chart {
                    SectorMark(angle: .value("Time Spent", 1-viewModel.secondsLeft / viewModel.sessionLength))
                        .foregroundStyle(.clear)
                    SectorMark(angle: .value("Time Left", viewModel.secondsLeft / viewModel.sessionLength))
                        .foregroundStyle(.blue)
                }
                .padding(40)

                Text(
                    viewModel.secondsLeft,
                    format: .units(
                        allowed: [.minutes, .seconds],
                        width: .condensedAbbreviated,
                        zeroValueUnits: .show(length: 2)
                    )
                )
                .font(.title.monospaced())
                .contentTransition(.numericText(countsDown: true))

                HStack {
                    Button(action: { viewModel.playButtonPressed() }) {
                        Image(systemName: "play.fill")
                    }

                    Button(action: { viewModel.pauseButtonPressed() }) {
                        Image(systemName: "pause.fill")
                    }
                }

                Spacer()
            }
            .padding()

            VStack(alignment: .leading, spacing: 0) {
                List(
                    $viewModel.participants,
                    selection: $selection
                ) { $participant in
                    Label(
                        title: {
                            TextField("Name", text: $participant.name)
                        },
                        icon: {
                            if viewModel.currentParticipantId == participant.id {
                                Image(systemName: "arrowtriangle.forward.fill")
                            }
                        }
                    )
                }
                .overlay {
                    if viewModel.participants.isEmpty {
                        ContentUnavailableView("Add participants to start mobbing", systemImage: "person.fill.badge.plus")
                    }
                }

                HStack {
                    Button(action: { viewModel.addButtonPressed() }) {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.borderless)
                    .frame(width: 20, height: 20)

                    Divider()

                    Button(action: { viewModel.minusButtonPressed(selection: selection) }) {
                        Image(systemName: "minus")
                    }
                    .buttonStyle(.borderless)
                    .frame(width: 20, height: 20)
                }
                .frame(height: 20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(4)
                .background(.quinary)
            }
        }
    }
}

#Preview {
    ContentView(viewModel: ContentViewModel())
}
