import SwiftUI

struct FavoritesListsView: View {
    @StateObject var viewModel: FavoritesViewModel
    let onSelectList: (FavoriteListSummary) -> Void

    @State private var isShowingCreate: Bool = false
    @State private var newListName: String = ""
    @State private var listToDelete: FavoriteListSummary?
    @State private var listToRename: FavoriteListSummary?
    @State private var renameText: String = ""

    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 4) {
                    Text("Tab.Favorites")
                        .font(.largeTitle)
                        .bold()

                    Text("Favorites.Subtitle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.bottom, 6)
            if viewModel.lists.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "heart.text.square")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("Favorites.EmptyLists")
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Text("Favorites.SwipeHint.Lists")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                List {
                    ForEach(viewModel.lists) { list in
                        Button {
                            onSelectList(list)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(list.name)
                                        .font(.headline)
                                    Text("Favorites.MovieCount \(list.movieCount)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(list.updatedAt, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button {
                                listToRename = list
                                renameText = list.name
                            } label: {
                                Text("Common.Rename")
                            }

                            Button(role: .destructive) {
                                listToDelete = list
                            } label: {
                                Text("Common.Delete")
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingCreate = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Favorites.NewList")
            }
        }
        .onAppear {
            viewModel.loadLists()
        }
        .alert("Error", isPresented: Binding(get: {
            viewModel.errorMessage != nil
        }, set: { _ in
            viewModel.errorMessage = nil
        })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("Favorites.DeleteListTitle", isPresented: Binding(get: {
            listToDelete != nil
        }, set: { _ in
            listToDelete = nil
        })) {
            Button("Common.Delete", role: .destructive) {
                if let list = listToDelete {
                    viewModel.deleteList(id: list.id)
                }
                listToDelete = nil
            }
            Button("Common.Cancel", role: .cancel) {
                listToDelete = nil
            }
        } message: {
            Text("Common.DeleteWarning")
        }
        .alert("Favorites.RenameTitle", isPresented: Binding(get: {
            listToRename != nil
        }, set: { _ in
            listToRename = nil
        })) {
            TextField("Favorites.ListName", text: $renameText)
            Button("Common.Save") {
                if let list = listToRename {
                    let name = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty {
                        viewModel.renameList(id: list.id, newName: name)
                    }
                }
                listToRename = nil
            }
            Button("Common.Cancel", role: .cancel) {
                listToRename = nil
            }
        } message: {
            Text("Favorites.RenameHint")
        }
        .sheet(isPresented: $isShowingCreate) {
            NavigationStack {
                Form {
                    TextField("Favorites.ListName", text: $newListName)
                }
                .navigationTitle("Favorites.NewList")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Common.Cancel") {
                            newListName = ""
                            isShowingCreate = false
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Common.Create") {
                            let name = newListName.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !name.isEmpty else { return }
                            viewModel.createList(name: name)
                            newListName = ""
                            isShowingCreate = false
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    FavoritesListsView(viewModel: FavoritesViewModel(), onSelectList: { _ in })
}
