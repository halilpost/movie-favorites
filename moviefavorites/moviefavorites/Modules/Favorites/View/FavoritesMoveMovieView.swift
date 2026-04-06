import SwiftUI

struct FavoritesMoveMovieView: View {
    let lists: [FavoriteListSummary]
    let currentListID: UUID
    let onSelect: (FavoriteListSummary) -> Void
    let onCancel: () -> Void

    private var availableLists: [FavoriteListSummary] {
        lists.filter { $0.id != currentListID }
    }

    var body: some View {
        NavigationStack {
            Group {
                if availableLists.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "tray")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        Text("Favorites.EmptyMoveLists")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(availableLists) { list in
                            Button {
                                onSelect(list)
                            } label: {
                                HStack {
                                    Text(list.name)
                                    Spacer()
                                    Text("\(list.movieCount)")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Favorites.MoveTo")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Common.Cancel") {
                        onCancel()
                    }
                }
            }
        }
    }
}

#Preview {
    FavoritesMoveMovieView(
        lists: [
            FavoriteListSummary(id: UUID(), name: "Sci-Fi", movieCount: 2, updatedAt: Date()),
            FavoriteListSummary(id: UUID(), name: "Drama", movieCount: 5, updatedAt: Date())
        ],
        currentListID: UUID(),
        onSelect: { _ in },
        onCancel: { }
    )
}
