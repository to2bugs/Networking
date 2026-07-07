//
//  MutationState.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/7.
//

import Foundation

enum MutationState {
	case idle
	case inProgress(MutationOperation)
	case succeeded(MutationOperation)
	case failed(MutationOperation, String)
}

enum MutationOperation {
	case create
	case update
	case delete
}
