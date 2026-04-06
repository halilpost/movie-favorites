import SwiftUI

struct SelectFavoriteListView: View {
    let lists: [FavoriteListSummary]
    let onSelect: (FavoriteListSummary) -> Void
    let onCreateList: (String) -> Void
    let onCancel: () -> Void

    @State private var isShowingNewListAlert: Bool = false
    @State private var newListName: String = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(lists) { list in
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
            .navigationTitle("Favorites.ChooseList")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Common.Cancel") {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Favorites.NewList") {
                        isShowingNewListAlert = true
                    }
                }
            }
            .alert("Favorites.NewList", isPresented: $isShowingNewListAlert) {
                TextField("Favorites.ListName", text: $newListName)
                Button("Common.Create") {
                    let trimmed = newListName.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    onCreateList(trimmed)
                    newListName = ""
                }
                Button("Common.Cancel", role: .cancel) {
                    newListName = ""
                }
            }
        }
    }
}

#Preview {
    SelectFavoriteListView(
        lists: [
            FavoriteListSummary(id: UUID(), name: "Sci-Fi", movieCount: 2, updatedAt: Date())
        ],
        onSelect: { _ in },
        onCreateList: { _ in },
        onCancel: { }
    )
}
