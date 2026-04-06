import SwiftUI

protocol Coordinator {
    associatedtype CoordinatorView: View
    @ViewBuilder func start() -> CoordinatorView
}
