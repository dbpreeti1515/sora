//
//  BottomViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 11/08/25.
//
import SwiftUI

class BottomViewModel: ObservableObject {
    static let shared = BottomViewModel()
    
    @Published var cartItemCount: Int = 0
    
    private init() {}
}
