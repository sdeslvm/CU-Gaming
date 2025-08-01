import SwiftUI
import Foundation

struct CUEntryScreen: View {
    @StateObject private var loader: CUWebLoader

    init(loader: CUWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            CUWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                CUProgressIndicator(value: percent)
            case .failure(let err):
                CUErrorIndicator(err: err) // err теперь String
            case .noConnection:
                CUOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct CUProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            CULoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct CUErrorIndicator: View {
    let err: String // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct CUOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
