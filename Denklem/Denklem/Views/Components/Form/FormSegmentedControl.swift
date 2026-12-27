//
//  FormSegmentedControl.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Segmented Control
/// Choice between a few short answers inside a FormCard.
/// The system control itself, because SwiftUI's segmented picker ignores the font: its small text
/// looks lost in the wide segments of a form. It also writes every part in the same color: with only two
/// parts it is hard to see which one is selected, so the other one is gray here.
@available(iOS 26.0, *)
struct FormSegmentedControl<Option: Hashable>: UIViewRepresentable {
    @Environment(\.theme) private var theme

    @Binding var selection: Option
    let options: [Option]
    let title: (Option) -> String

    static var height: CGFloat { 40 }
    static var fontSize: CGFloat { 17 }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UISegmentedControl {
        let control = UISegmentedControl(items: options.map(title))
        control.setTitleTextAttributes([.font: UIFont.systemFont(ofSize: Self.fontSize, weight: .medium),
                                        .foregroundColor: UIColor(theme.segmentText)], for: .normal)
        control.setTitleTextAttributes([.font: UIFont.systemFont(ofSize: Self.fontSize, weight: .semibold),
                                        .foregroundColor: UIColor.label], for: .selected)
        control.addTarget(context.coordinator, action: #selector(Coordinator.valueChanged), for: .valueChanged)
        return control
    }

    func updateUIView(_ control: UISegmentedControl, context: Context) {
        context.coordinator.parent = self

        // The titles follow the app language
        for (index, option) in options.enumerated() where control.titleForSegment(at: index) != title(option) {
            control.setTitle(title(option), forSegmentAt: index)
        }

        let index = options.firstIndex(of: selection) ?? UISegmentedControl.noSegment
        if control.selectedSegmentIndex != index {
            control.selectedSegmentIndex = index
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UISegmentedControl, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? uiView.intrinsicContentSize.width, height: Self.height)
    }

    @MainActor
    final class Coordinator: NSObject {
        var parent: FormSegmentedControl

        init(_ parent: FormSegmentedControl) { self.parent = parent }

        @objc func valueChanged(_ control: UISegmentedControl) {
            guard parent.options.indices.contains(control.selectedSegmentIndex) else { return }
            parent.selection = parent.options[control.selectedSegmentIndex]
        }
    }
}
