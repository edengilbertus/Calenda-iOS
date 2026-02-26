import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = DeferredViewModel()

    var body: some View {
        Group {
            if let vm = viewModel.resolved {
                CalendaRootView(viewModel: vm)
            } else {
                AppColors.backgroundCream.ignoresSafeArea()
            }
        }
        .onAppear {
            if viewModel.resolved == nil {
                viewModel.resolved = CalendaViewModel(context: viewContext)
            }
        }
        .preferredColorScheme(.light)
    }
}

private final class DeferredViewModel: ObservableObject {
    @Published var resolved: CalendaViewModel?
}
