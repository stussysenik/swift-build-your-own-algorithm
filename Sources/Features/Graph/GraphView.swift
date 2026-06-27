import ComposableArchitecture
import SwiftUI

struct GraphView: View {
    let store: StoreOf<GraphFeature>

    var body: some View {
        NavigationStack {
            Group {
                if store.nodes.isEmpty {
                    ContentUnavailableView(
                        "Knowledge Graph",
                        systemImage: "circle.hexagongrid",
                        description: Text("Connections between your saved items appear here")
                    )
                } else {
                    GraphCanvas(nodes: store.nodes, edges: store.edges)
                }
            }
            .navigationTitle("Graph")
        }
        .onAppear { store.send(.onAppear) }
        .onDisappear { store.send(.onDisappear) }
    }
}

// Radial layout placeholder — force-directed layout lands in task 5.2
private struct GraphCanvas: View {
    let nodes: [GraphFeature.GraphNode]
    let edges: [GraphFeature.GraphEdge]

    var body: some View {
        Canvas { ctx, size in
            let positions = radialLayout(nodes: nodes, in: size)

            for edge in edges {
                guard let from = positions[edge.sourceID], let to = positions[edge.targetID] else { continue }
                var path = Path()
                path.move(to: from)
                path.addLine(to: to)
                ctx.stroke(path, with: .color(.secondary.opacity(0.25)), lineWidth: 1)
            }

            for node in nodes {
                guard let pos = positions[node.id] else { continue }
                let r: CGFloat = node.kind == .tag ? 5 : 8
                let rect = CGRect(x: pos.x - r, y: pos.y - r, width: r * 2, height: r * 2)
                ctx.fill(Path(ellipseIn: rect), with: .color(color(for: node.kind)))
                ctx.draw(
                    Text(node.label).font(.system(size: 9)).foregroundStyle(.primary),
                    at: CGPoint(x: pos.x, y: pos.y + r + 8),
                    anchor: .top
                )
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .accessibilityLabel("Knowledge graph — \(nodes.count) nodes, \(edges.count) connections")
    }

    private func radialLayout(nodes: [GraphFeature.GraphNode], in size: CGSize) -> [String: CGPoint] {
        guard !nodes.isEmpty else { return [:] }
        let cx = size.width / 2, cy = size.height / 2
        let radius = min(cx, cy) * 0.7
        return Dictionary(uniqueKeysWithValues: nodes.enumerated().map { i, node in
            let angle = 2 * Double.pi * Double(i) / Double(nodes.count) - .pi / 2
            return (node.id, CGPoint(x: cx + radius * cos(angle), y: cy + radius * sin(angle)))
        })
    }

    private func color(for kind: GraphFeature.GraphNode.NodeKind) -> Color {
        switch kind {
        case .card: .accentColor
        case .tag: .orange
        case .space: .purple
        }
    }
}
