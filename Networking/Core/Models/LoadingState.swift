//
//  LoadingState.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/6.
//  页面的状态

import Foundation

enum LoadingState<Value: Decodable> {
	case idle 				// 空闲态
	case loading            // 加载态
	case empty              // 没有数据态
	case error(String)      // 错误态，会获取到错误的信息
	case loaded(Value)      // 加载完毕态，会获取到数据Value
}
