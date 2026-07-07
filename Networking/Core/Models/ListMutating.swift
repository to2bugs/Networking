//
//  ListMutating.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/7.
//

/**
 详细解释：

 定义了一个协议
 protocol ListMutating —— 定义了一个名为 ListMutating 的协议。
  : AnyObject —— 协议继承
 这个协议继承自 AnyObject。
 AnyObject 是 Swift 中一个特殊的协议，表示任意引用类型（Reference Type）。
 继承 AnyObject 后，只有类（class） 可以遵守这个协议，结构体（struct）和枚举（enum）无法遵守。


 为什么这么写？
 这是 Swift 中限制协议只能被 class 遵守的经典写法，常见用途有：

 Delegate 协议（最常见）
 需要使用 weak 引用的协议（因为 weak 只能用于 class 类型）
 希望协议具有引用语义，而不是值语义
 需要在协议中使用 NSObjectProtocol 相关特性时
 */

import Foundation

// 继承 AnyObject 后，只有类（class） 可以遵守这个协议，结构体（struct）和枚举（enum）无法遵守
protocol ListMutating: AnyObject {
	associatedtype Item: Identifiable & Decodable
	
	var loadingState: LoadingState<[Item]> {get set}
}

extension ListMutating {
	func insertOrStartItem(with item: Item) {
		switch loadingState {
			case .loaded(var items):
				items.insert(item, at: 0)
				loadingState = .loaded(items)
			default:
				loadingState = .loaded([item]) //其他态，比如错误态，就生成一个product在页面显示
		}
	}
	
	func replaceItemIfLoaded(with item: Item) {
		guard case .loaded(var items) = loadingState else {
			return
		}
		guard let index = items.firstIndex(where: { $0.id == item.id }) else {
			return
		}
		
		items[index] = item
		loadingState = .loaded(items)
	}
	
	func deleteItemIfLoaded(id: Int) {
		guard case .loaded(var items) = loadingState else {
			return
		}
		guard let index = items.firstIndex(where: { $0.id as! Int == id }) else {
			return
		}
		items.remove(at: index)
		loadingState = .loaded(items)
	}
}
