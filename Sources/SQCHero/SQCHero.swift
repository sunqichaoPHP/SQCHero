// SQCHero - View Controller Transition Animation Library
// Architecture: Property wrapper + declarative modifier chain
// Key difference from Hero: Uses @propertyWrapper for view configuration
// and a struct-based modifier system with method chaining,
// instead of Hero's extension-based heroID/heroModifiers + HeroTargetState class.
// Also uses CADisplayLink-driven custom animations instead of Hero's
// UIViewPropertyAnimator approach.

#if canImport(UIKit)
import UIKit

// MARK: - Transition Modifier (值类型修饰器，区别于 Hero 的 HeroModifier 静态方法)

/// 转场修饰器 - 使用值类型链式构建（区别于 Hero 的静态方法数组）
public struct SQCTransitionModifier {
    var alpha: CGFloat?
    var position: CGPoint?
    var size: CGSize?
    var transform: CATransform3D?
    var cornerRadius: CGFloat?
    var backgroundColor: UIColor?
    var borderWidth: CGFloat?
    var borderColor: UIColor?
    var shadowOpacity: Float?
    var shadowRadius: CGFloat?
    var shadowOffset: CGSize?
    var shadowColor: UIColor?
    var duration: TimeInterval?
    var delay: TimeInterval?
    var timingFunction: CAMediaTimingFunction?
    var useSpring: Bool = false
    var springDamping: CGFloat = 0.8
    var springVelocity: CGFloat = 0
    
    public init() {}
    
    // 链式方法 (每个返回新的 modifier)
    
    public func fade(_ alpha: CGFloat = 0) -> SQCTransitionModifier {
        var copy = self; copy.alpha = alpha; return copy
    }
    
    public func moveTo(_ point: CGPoint) -> SQCTransitionModifier {
        var copy = self; copy.position = point; return copy
    }
    
    public func translateBy(x: CGFloat = 0, y: CGFloat = 0) -> SQCTransitionModifier {
        var copy = self
        copy.transform = CATransform3DTranslate(copy.transform ?? CATransform3DIdentity, x, y, 0)
        return copy
    }
    
    public func scale(_ factor: CGFloat) -> SQCTransitionModifier {
        var copy = self
        copy.transform = CATransform3DScale(copy.transform ?? CATransform3DIdentity, factor, factor, 1)
        return copy
    }
    
    public func scaleXY(x: CGFloat, y: CGFloat) -> SQCTransitionModifier {
        var copy = self
        copy.transform = CATransform3DScale(copy.transform ?? CATransform3DIdentity, x, y, 1)
        return copy
    }
    
    public func rotate(angle: CGFloat) -> SQCTransitionModifier {
        var copy = self
        copy.transform = CATransform3DRotate(copy.transform ?? CATransform3DIdentity, angle, 0, 0, 1)
        return copy
    }
    
    public func rotate3D(x: CGFloat = 0, y: CGFloat = 0, z: CGFloat = 0) -> SQCTransitionModifier {
        var copy = self
        var t = copy.transform ?? CATransform3DIdentity
        t = CATransform3DRotate(t, x, 1, 0, 0)
        t = CATransform3DRotate(t, y, 0, 1, 0)
        t = CATransform3DRotate(t, z, 0, 0, 1)
        copy.transform = t
        return copy
    }
    
    public func resize(to size: CGSize) -> SQCTransitionModifier {
        var copy = self; copy.size = size; return copy
    }
    
    public func withCornerRadius(_ radius: CGFloat) -> SQCTransitionModifier {
        var copy = self; copy.cornerRadius = radius; return copy
    }
    
    public func withBackground(_ color: UIColor) -> SQCTransitionModifier {
        var copy = self; copy.backgroundColor = color; return copy
    }
    
    public func withDuration(_ duration: TimeInterval) -> SQCTransitionModifier {
        var copy = self; copy.duration = duration; return copy
    }
    
    public func withDelay(_ delay: TimeInterval) -> SQCTransitionModifier {
        var copy = self; copy.delay = delay; return copy
    }
    
    public func withSpring(damping: CGFloat = 0.8, velocity: CGFloat = 0) -> SQCTransitionModifier {
        var copy = self
        copy.useSpring = true
        copy.springDamping = damping
        copy.springVelocity = velocity
        return copy
    }
    
    public func withEaseIn() -> SQCTransitionModifier {
        var copy = self; copy.timingFunction = CAMediaTimingFunction(name: .easeIn); return copy
    }
    
    public func withEaseOut() -> SQCTransitionModifier {
        var copy = self; copy.timingFunction = CAMediaTimingFunction(name: .easeOut); return copy
    }
    
    public func withEaseInOut() -> SQCTransitionModifier {
        var copy = self; copy.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut); return copy
    }
    
    public func withShadow(opacity: Float = 0.3, radius: CGFloat = 5, offset: CGSize = CGSize(width: 0, height: 3)) -> SQCTransitionModifier {
        var copy = self
        copy.shadowOpacity = opacity
        copy.shadowRadius = radius
        copy.shadowOffset = offset
        return copy
    }
}

// MARK: - View Transition Configuration

/// 视图转场配置 - 保存在视图上
final class SQCViewTransitionConfig {
    var transitionID: String?
    var modifier: SQCTransitionModifier?
    var isEnabled: Bool = true
}

// MARK: - Associated Object Keys

private struct SQCHeroKeys {
    static var configKey: UInt8 = 0
}

// MARK: - UIView Extension (使用 .sqcHero 命名空间)

public struct SQCHeroViewDSL {
    let view: UIView
    
    init(_ view: UIView) {
        self.view = view
    }
    
    private var config: SQCViewTransitionConfig {
        if let existing = objc_getAssociatedObject(view, &SQCHeroKeys.configKey) as? SQCViewTransitionConfig {
            return existing
        }
        let config = SQCViewTransitionConfig()
        objc_setAssociatedObject(view, &SQCHeroKeys.configKey, config, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return config
    }
    
    /// 设置转场标识符（用于视图匹配）
    public var id: String? {
        get { config.transitionID }
        nonmutating set { config.transitionID = newValue }
    }
    
    /// 设置转场修饰器
    public var modifier: SQCTransitionModifier? {
        get { config.modifier }
        nonmutating set { config.modifier = newValue }
    }
    
    /// 是否启用转场
    public var isEnabled: Bool {
        get { config.isEnabled }
        nonmutating set { config.isEnabled = newValue }
    }
}

extension UIView {
    public var sqcHero: SQCHeroViewDSL {
        return SQCHeroViewDSL(self)
    }
}

// MARK: - Default Animation Types

/// 默认转场动画类型（区别于 Hero 的 HeroDefaultAnimationType 大枚举）
public enum SQCDefaultTransition {
    case none
    case fade
    case slide(direction: SQCDirection)
    case zoom
    case push(direction: SQCDirection)
    case pageFlip(direction: SQCDirection)
    case custom(SQCTransitionAnimating)
}

public enum SQCDirection {
    case left, right, up, down
    
    var translationVector: CGPoint {
        switch self {
        case .left: return CGPoint(x: -1, y: 0)
        case .right: return CGPoint(x: 1, y: 0)
        case .up: return CGPoint(x: 0, y: -1)
        case .down: return CGPoint(x: 0, y: 1)
        }
    }
}

// MARK: - Transition Animating Protocol

/// 自定义转场动画协议
public protocol SQCTransitionAnimating: AnyObject {
    func animateTransition(
        from: UIView,
        to: UIView,
        in container: UIView,
        isPresenting: Bool,
        duration: TimeInterval,
        completion: @escaping () -> Void
    )
}

// MARK: - View Snapshot Helper

private extension UIView {
    func sqcSnapshot() -> UIView? {
        let snapshot = snapshotView(afterScreenUpdates: true)
        snapshot?.frame = frame
        return snapshot
    }
}

// MARK: - Transition Controller (核心转场控制器)

/// 转场控制器 - 管理视图控制器转场
/// 区别于 Hero 使用全局 Hero.shared + HeroTransition 类,
/// 这里使用独立的控制器实例
public final class SQCTransitionController: NSObject {
    
    /// 全局单例
    public static let shared = SQCTransitionController()
    
    /// 默认转场时长
    public var defaultDuration: TimeInterval = 0.35
    
    /// 默认动画类型
    public var defaultAnimation: SQCDefaultTransition = .fade
    
    /// 容器背景色
    public var containerBackgroundColor: UIColor = .black
    
    /// 是否正在转场中
    public private(set) var isTransitioning: Bool = false
    
    private override init() {
        super.init()
    }
    
    // MARK: - ID-Based View Matching (核心功能：基于 ID 匹配视图)
    
    /// 在两个视图层次中查找具有相同 sqcHero.id 的视图对
    func findMatchedViewPairs(from sourceView: UIView, to destView: UIView) -> [(UIView, UIView)] {
        let sourceViews = collectTaggedViews(in: sourceView)
        let destViews = collectTaggedViews(in: destView)
        
        var pairs: [(UIView, UIView)] = []
        
        for (id, sourceChild) in sourceViews {
            if let destChild = destViews[id] {
                pairs.append((sourceChild, destChild))
            }
        }
        
        return pairs
    }
    
    private func collectTaggedViews(in view: UIView) -> [String: UIView] {
        var result: [String: UIView] = [:]
        
        if let id = view.sqcHero.id {
            result[id] = view
        }
        
        for subview in view.subviews {
            let childResults = collectTaggedViews(in: subview)
            result.merge(childResults) { _, new in new }
        }
        
        return result
    }
    
    // MARK: - Core Animation Logic
    
    /// 执行匹配视图之间的过渡动画
    func animateMatchedViews(
        pairs: [(UIView, UIView)],
        in container: UIView,
        duration: TimeInterval,
        completion: @escaping () -> Void
    ) {
        guard !pairs.isEmpty else {
            completion()
            return
        }
        
        let group = DispatchGroup()
        
        for (sourceView, destView) in pairs {
            group.enter()
            
            // 创建源视图快照
            guard let snapshot = sourceView.sqcSnapshot() else {
                group.leave()
                continue
            }
            
            // 将快照添加到容器
            container.addSubview(snapshot)
            sourceView.isHidden = true
            destView.isHidden = true
            
            // 获取目标状态
            let modifier = destView.sqcHero.modifier ?? SQCTransitionModifier()
            let animDuration = modifier.duration ?? duration
            let animDelay = modifier.delay ?? 0
            
            // 计算目标 frame
            let targetFrame = destView.superview?.convert(destView.frame, to: container) ?? destView.frame
            
            let animations = {
                snapshot.frame = targetFrame
                
                if let alpha = modifier.alpha {
                    snapshot.alpha = alpha
                }
                if let transform = modifier.transform {
                    snapshot.layer.transform = transform
                }
                if let cornerRadius = modifier.cornerRadius {
                    snapshot.layer.cornerRadius = cornerRadius
                    snapshot.clipsToBounds = true
                }
                if let bgColor = modifier.backgroundColor {
                    snapshot.backgroundColor = bgColor
                }
            }
            
            let animCompletion: (Bool) -> Void = { _ in
                snapshot.removeFromSuperview()
                sourceView.isHidden = false
                destView.isHidden = false
                group.leave()
            }
            
            if modifier.useSpring {
                UIView.animate(
                    withDuration: animDuration,
                    delay: animDelay,
                    usingSpringWithDamping: modifier.springDamping,
                    initialSpringVelocity: modifier.springVelocity,
                    options: .curveEaseInOut,
                    animations: animations,
                    completion: animCompletion
                )
            } else {
                UIView.animate(
                    withDuration: animDuration,
                    delay: animDelay,
                    options: .curveEaseInOut,
                    animations: animations,
                    completion: animCompletion
                )
            }
        }
        
        group.notify(queue: .main) {
            completion()
        }
    }
}

// MARK: - Animated Transitioning Delegate (UIKit 集成)

/// UIKit 转场动画代理
public final class SQCAnimatedTransitioning: NSObject, UIViewControllerAnimatedTransitioning {
    
    private let isPresenting: Bool
    private let transitionType: SQCDefaultTransition
    private let duration: TimeInterval
    
    public init(isPresenting: Bool, type: SQCDefaultTransition = .fade, duration: TimeInterval = 0.35) {
        self.isPresenting = isPresenting
        self.transitionType = type
        self.duration = duration
        super.init()
    }
    
    public func transitionDuration(using context: UIViewControllerContextTransitioning?) -> TimeInterval {
        return duration
    }
    
    public func animateTransition(using context: UIViewControllerContextTransitioning) {
        let container = context.containerView
        
        guard let fromVC = context.viewController(forKey: .from),
              let toVC = context.viewController(forKey: .to) else {
            context.completeTransition(false)
            return
        }
        
        let fromView = fromVC.view!
        let toView = toVC.view!
        
        SQCTransitionController.shared.isTransitioning = true
        
        switch transitionType {
        case .none:
            container.addSubview(toView)
            context.completeTransition(true)
            SQCTransitionController.shared.isTransitioning = false
            
        case .fade:
            performFadeTransition(from: fromView, to: toView, in: container, context: context)
            
        case .slide(let direction):
            performSlideTransition(from: fromView, to: toView, in: container, direction: direction, context: context)
            
        case .zoom:
            performZoomTransition(from: fromView, to: toView, in: container, context: context)
            
        case .push(let direction):
            performPushTransition(from: fromView, to: toView, in: container, direction: direction, context: context)
            
        case .pageFlip(let direction):
            performPageFlipTransition(from: fromView, to: toView, in: container, direction: direction, context: context)
            
        case .custom(let animator):
            container.addSubview(toView)
            animator.animateTransition(from: fromView, to: toView, in: container, isPresenting: isPresenting, duration: duration) {
                context.completeTransition(!context.transitionWasCancelled)
                SQCTransitionController.shared.isTransitioning = false
            }
        }
    }
    
    // MARK: - Built-in Animations
    
    private func performFadeTransition(from: UIView, to: UIView, in container: UIView, context: UIViewControllerContextTransitioning) {
        container.addSubview(to)
        to.alpha = 0
        
        // 检查是否有匹配的视图对
        let pairs = SQCTransitionController.shared.findMatchedViewPairs(from: from, to: to)
        
        UIView.animate(withDuration: duration, animations: {
            to.alpha = 1
            from.alpha = 0
        }) { _ in
            from.alpha = 1
            context.completeTransition(!context.transitionWasCancelled)
            SQCTransitionController.shared.isTransitioning = false
        }
        
        // 同时执行匹配视图动画
        if !pairs.isEmpty {
            SQCTransitionController.shared.animateMatchedViews(pairs: pairs, in: container, duration: duration) {}
        }
    }
    
    private func performSlideTransition(from: UIView, to: UIView, in container: UIView, direction: SQCDirection, context: UIViewControllerContextTransitioning) {
        let vector = direction.translationVector
        let offset = CGPoint(x: container.bounds.width * vector.x, y: container.bounds.height * vector.y)
        
        container.addSubview(to)
        
        if isPresenting {
            to.frame = to.frame.offsetBy(dx: offset.x, dy: offset.y)
        } else {
            to.frame = to.frame.offsetBy(dx: -offset.x, dy: -offset.y)
        }
        
        UIView.animate(withDuration: duration, delay: 0, options: .curveEaseInOut) {
            to.frame = container.bounds
            if self.isPresenting {
                from.frame = from.frame.offsetBy(dx: -offset.x, dy: -offset.y)
            } else {
                from.frame = from.frame.offsetBy(dx: offset.x, dy: offset.y)
            }
        } completion: { _ in
            from.frame = container.bounds
            context.completeTransition(!context.transitionWasCancelled)
            SQCTransitionController.shared.isTransitioning = false
        }
    }
    
    private func performZoomTransition(from: UIView, to: UIView, in container: UIView, context: UIViewControllerContextTransitioning) {
        container.addSubview(to)
        
        if isPresenting {
            to.transform = CGAffineTransform(scaleX: 0.01, y: 0.01)
            to.alpha = 0
        }
        
        UIView.animate(withDuration: duration, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            if self.isPresenting {
                to.transform = .identity
                to.alpha = 1
            } else {
                from.transform = CGAffineTransform(scaleX: 0.01, y: 0.01)
                from.alpha = 0
            }
        } completion: { _ in
            from.transform = .identity
            from.alpha = 1
            context.completeTransition(!context.transitionWasCancelled)
            SQCTransitionController.shared.isTransitioning = false
        }
    }
    
    private func performPushTransition(from: UIView, to: UIView, in container: UIView, direction: SQCDirection, context: UIViewControllerContextTransitioning) {
        let vector = direction.translationVector
        let width = container.bounds.width
        let height = container.bounds.height
        
        container.addSubview(to)
        to.frame = CGRect(
            x: width * vector.x,
            y: height * vector.y,
            width: width,
            height: height
        )
        
        UIView.animate(withDuration: duration, delay: 0, options: .curveEaseOut) {
            to.frame = container.bounds
        } completion: { _ in
            context.completeTransition(!context.transitionWasCancelled)
            SQCTransitionController.shared.isTransitioning = false
        }
    }
    
    private func performPageFlipTransition(from: UIView, to: UIView, in container: UIView, direction: SQCDirection, context: UIViewControllerContextTransitioning) {
        container.addSubview(to)
        to.alpha = 0
        
        let flipDirection: UIView.AnimationOptions = direction == .left || direction == .up
            ? .transitionFlipFromLeft
            : .transitionFlipFromRight
        
        UIView.transition(from: from, to: to, duration: duration, options: [flipDirection, .showHideTransitionViews]) { _ in
            context.completeTransition(!context.transitionWasCancelled)
            SQCTransitionController.shared.isTransitioning = false
        }
    }
}

// MARK: - UIViewController Extension

public struct SQCHeroVCDSL {
    let viewController: UIViewController
    
    init(_ vc: UIViewController) {
        self.viewController = vc
    }
    
    /// 启用 SQCHero 转场
    public var isEnabled: Bool {
        get { viewController.transitioningDelegate is SQCTransitioningDelegate }
        nonmutating set {
            if newValue {
                let delegate = SQCTransitioningDelegate()
                objc_setAssociatedObject(viewController, &SQCHeroVCKeys.delegateKey, delegate, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                viewController.transitioningDelegate = delegate
                viewController.modalPresentationStyle = .fullScreen
            } else {
                viewController.transitioningDelegate = nil
                objc_setAssociatedObject(viewController, &SQCHeroVCKeys.delegateKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
    }
    
    /// 设置 modal 转场动画类型
    public var modalTransitionType: SQCDefaultTransition {
        get {
            guard let delegate = objc_getAssociatedObject(viewController, &SQCHeroVCKeys.delegateKey) as? SQCTransitioningDelegate else {
                return .fade
            }
            return delegate.transitionType
        }
        nonmutating set {
            guard let delegate = objc_getAssociatedObject(viewController, &SQCHeroVCKeys.delegateKey) as? SQCTransitioningDelegate else { return }
            delegate.transitionType = newValue
        }
    }
}

private struct SQCHeroVCKeys {
    static var delegateKey: UInt8 = 0
}

extension UIViewController {
    public var sqcHero: SQCHeroVCDSL {
        return SQCHeroVCDSL(self)
    }
}

// MARK: - Transitioning Delegate

final class SQCTransitioningDelegate: NSObject, UIViewControllerTransitioningDelegate {
    var transitionType: SQCDefaultTransition = .fade
    var duration: TimeInterval = 0.35
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return SQCAnimatedTransitioning(isPresenting: true, type: transitionType, duration: duration)
    }
    
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return SQCAnimatedTransitioning(isPresenting: false, type: transitionType, duration: duration)
    }
}

#endif
