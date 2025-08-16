import SwiftUI

struct TerminalSplitTreeView: View {
    let tree: SplitTree<Lumix.SurfaceView>
    let onResize: (SplitTree<Lumix.SurfaceView>.Node, Double) -> Void

    var body: some View {
        if let node = tree.zoomed ?? tree.root {
            TerminalSplitSubtreeView(
                node: node,
                isRoot: node == tree.root,
                onResize: onResize)
            // This is necessary because we can't rely on SwiftUI's implicit
            // structural identity to detect changes to this view. Due to
            // the tree structure of splits it could result in bad beaviors.
            // See: https://github.com/lumix-org/lumix/issues/7546
            .id(node.structuralIdentity)
        }
    }
}

struct TerminalSplitSubtreeView: View {
    @EnvironmentObject var lumix: Lumix.App

    let node: SplitTree<Lumix.SurfaceView>.Node
    var isRoot: Bool = false
    let onResize: (SplitTree<Lumix.SurfaceView>.Node, Double) -> Void

    var body: some View {
        switch (node) {
        case .leaf(let leafView):
            Lumix.InspectableSurface(
                surfaceView: leafView,
                isSplit: !isRoot)
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Terminal pane")

        case .split(let split):
            let splitViewDirection: SplitViewDirection = switch (split.direction) {
            case .horizontal: .horizontal
            case .vertical: .vertical
            }

            SplitView(
                splitViewDirection,
                .init(get: {
                    CGFloat(split.ratio)
                }, set: {
                    onResize(node, $0)
                }),
                dividerColor: lumix.config.splitDividerColor,
                resizeIncrements: .init(width: 1, height: 1),
                left: {
                    TerminalSplitSubtreeView(node: split.left, onResize: onResize)
                },
                right: {
                    TerminalSplitSubtreeView(node: split.right, onResize: onResize)
                }
            )
        }
    }
}
