//
//  View+Extension.swift
//  Caudex
//

import SwiftUI

extension View {
    /// 현재 활성화된 키보드를 내립니다.
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
