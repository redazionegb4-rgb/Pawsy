import SwiftUI
import SceneKit

enum Pet3DAction {
    case idle, eating, showering, playing, sleeping, cuddling
}

struct Pet3DView: UIViewRepresentable {
    let pet: Pet
    let action: Pet3DAction

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView(frame: .zero)
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        view.autoenablesDefaultLighting = false
        view.allowsCameraControl = false
        view.isPlaying = true
        view.scene = context.coordinator.buildScene(for: pet)
        context.coordinator.sceneView = view
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        if context.coordinator.currentKind != pet.kind {
            uiView.scene = context.coordinator.buildScene(for: pet)
        }
        context.coordinator.perform(action)
    }

    final class Coordinator {
        weak var sceneView: SCNView?
        var currentKind: Pet.Kind?
        private var petRoot = SCNNode()
        private var head = SCNNode()
        private var mouth = SCNNode()
        private var tail = SCNNode()
        private var bowl = SCNNode()
        private var foodNodes: [SCNNode] = []
        private var ball = SCNNode()
        private var shower = SCNNode()
        private var zzz = SCNNode()
        private var floor = SCNNode()
        private var currentAction: Pet3DAction = .idle

        func buildScene(for pet: Pet) -> SCNScene {
            currentKind = pet.kind
            let scene = SCNScene()

            let camera = SCNNode()
            camera.camera = SCNCamera()
            camera.camera?.fieldOfView = 42
            camera.position = SCNVector3(0, 1.6, 6.4)
            camera.eulerAngles.x = -0.08
            scene.rootNode.addChildNode(camera)

            let ambient = SCNNode()
            ambient.light = SCNLight()
            ambient.light?.type = .ambient
            ambient.light?.intensity = 650
            ambient.light?.color = UIColor(white: 0.95, alpha: 1)
            scene.rootNode.addChildNode(ambient)

            let key = SCNNode()
            key.light = SCNLight()
            key.light?.type = .omni
            key.light?.intensity = 1050
            key.light?.color = UIColor(red: 1, green: 0.91, blue: 0.78, alpha: 1)
            key.position = SCNVector3(-3, 4, 4)
            scene.rootNode.addChildNode(key)

            let rim = SCNNode()
            rim.light = SCNLight()
            rim.light?.type = .omni
            rim.light?.intensity = 700
            rim.light?.color = UIColor(red: 0.64, green: 0.74, blue: 1, alpha: 1)
            rim.position = SCNVector3(3, 2.8, 1)
            scene.rootNode.addChildNode(rim)

            floor = SCNNode(geometry: SCNFloor())
            floor.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.88, green: 0.72, blue: 0.52, alpha: 1)
            floor.geometry?.firstMaterial?.roughness.contents = 0.8
            floor.position.y = -1.55
            scene.rootNode.addChildNode(floor)

            let backWall = SCNNode(geometry: SCNBox(width: 9, height: 6, length: 0.12, chamferRadius: 0))
            backWall.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.96, green: 0.86, blue: 0.82, alpha: 1)
            backWall.position = SCNVector3(0, 1.2, -2.2)
            scene.rootNode.addChildNode(backWall)

            addRoomObjects(to: scene.rootNode)
            petRoot = buildPet(kind: pet.kind)
            scene.rootNode.addChildNode(petRoot)

            bowl = buildBowl()
            bowl.position = SCNVector3(0.95, -1.18, 0.75)
            bowl.isHidden = true
            scene.rootNode.addChildNode(bowl)

            ball = SCNNode(geometry: SCNSphere(radius: 0.28))
            ball.geometry?.firstMaterial?.diffuse.contents = UIColor.systemPink
            ball.geometry?.firstMaterial?.metalness.contents = 0.1
            ball.position = SCNVector3(-2.2, -1.2, 0.2)
            ball.isHidden = true
            scene.rootNode.addChildNode(ball)

            shower = buildShower()
            shower.position = SCNVector3(0, 2.8, 0)
            shower.isHidden = true
            scene.rootNode.addChildNode(shower)

            zzz = buildZZZ()
            zzz.position = SCNVector3(1.0, 1.8, 0)
            zzz.isHidden = true
            scene.rootNode.addChildNode(zzz)

            startIdle()
            return scene
        }

        private func buildPet(kind: Pet.Kind) -> SCNNode {
            let root = SCNNode()
            root.position = SCNVector3(0, -0.15, 0)

            let fur: UIColor
            switch kind {
            case .dog: fur = UIColor(red: 0.73, green: 0.42, blue: 0.20, alpha: 1)
            case .cat: fur = UIColor(red: 0.42, green: 0.43, blue: 0.56, alpha: 1)
            case .rabbit: fur = UIColor(red: 0.91, green: 0.82, blue: 0.85, alpha: 1)
            case .hamster: fur = UIColor(red: 0.84, green: 0.57, blue: 0.25, alpha: 1)
            }

            let body = SCNNode(geometry: SCNSphere(radius: kind == .hamster ? 0.88 : 0.82))
            body.scale = SCNVector3(0.95, 1.12, 0.82)
            body.position.y = -0.35
            applyMaterial(body, color: fur, roughness: 0.72)
            root.addChildNode(body)

            head = SCNNode(geometry: SCNSphere(radius: 0.72))
            head.position = SCNVector3(0, 0.75, 0.05)
            head.scale = SCNVector3(1.0, 0.95, 0.94)
            applyMaterial(head, color: fur, roughness: 0.68)
            root.addChildNode(head)

            addEars(kind: kind, fur: fur, to: head)
            addFace(kind: kind, to: head)
            addLegs(fur: fur, to: root)
            addTail(kind: kind, fur: fur, to: root)

            return root
        }

        private func addEars(kind: Pet.Kind, fur: UIColor, to node: SCNNode) {
            func capsule(_ radius: CGFloat, _ height: CGFloat) -> SCNNode {
                let n = SCNNode(geometry: SCNCapsule(capRadius: radius, height: height))
                applyMaterial(n, color: fur, roughness: 0.74)
                return n
            }

            switch kind {
            case .dog:
                for x in [-0.58, 0.58] {
                    let ear = capsule(0.18, 0.78)
                    ear.position = SCNVector3(Float(x), 0.43, -0.02)
                    ear.eulerAngles.z = Float(x < 0 ? 0.42 : -0.42)
                    node.addChildNode(ear)
                }
            case .cat:
                for x in [-0.48, 0.48] {
                    let cone = SCNNode(geometry: SCNCone(topRadius: 0, bottomRadius: 0.28, height: 0.65))
                    applyMaterial(cone, color: fur, roughness: 0.7)
                    cone.position = SCNVector3(Float(x), 0.58, 0)
                    cone.eulerAngles.z = Float(x < 0 ? 0.15 : -0.15)
                    node.addChildNode(cone)
                }
            case .rabbit:
                for x in [-0.25, 0.25] {
                    let ear = capsule(0.18, 1.28)
                    ear.position = SCNVector3(Float(x), 0.95, 0)
                    node.addChildNode(ear)
                }
            case .hamster:
                for x in [-0.48, 0.48] {
                    let ear = SCNNode(geometry: SCNSphere(radius: 0.24))
                    applyMaterial(ear, color: fur, roughness: 0.72)
                    ear.position = SCNVector3(Float(x), 0.48, 0)
                    node.addChildNode(ear)
                }
            }
        }

        private func addFace(kind: Pet.Kind, to node: SCNNode) {
            for x in [-0.24, 0.24] {
                let eye = SCNNode(geometry: SCNSphere(radius: 0.075))
                applyMaterial(eye, color: .black, roughness: 0.35)
                eye.position = SCNVector3(Float(x), 0.08, 0.67)
                node.addChildNode(eye)

                let shine = SCNNode(geometry: SCNSphere(radius: 0.022))
                applyMaterial(shine, color: .white, roughness: 0.1)
                shine.position = SCNVector3(-0.018, 0.024, 0.062)
                eye.addChildNode(shine)
            }

            let snout = SCNNode(geometry: SCNSphere(radius: 0.28))
            snout.scale = SCNVector3(1.15, 0.72, 0.58)
            snout.position = SCNVector3(0, -0.20, 0.64)
            applyMaterial(snout, color: UIColor(red: 0.93, green: 0.78, blue: 0.62, alpha: 1), roughness: 0.8)
            node.addChildNode(snout)

            let nose = SCNNode(geometry: SCNSphere(radius: 0.09))
            nose.scale = SCNVector3(1.15, 0.7, 0.65)
            nose.position = SCNVector3(0, -0.10, 0.86)
            applyMaterial(nose, color: .black, roughness: 0.4)
            node.addChildNode(nose)

            mouth = SCNNode(geometry: SCNCapsule(capRadius: 0.035, height: 0.23))
            mouth.eulerAngles.z = .pi / 2
            mouth.position = SCNVector3(0, -0.31, 0.87)
            applyMaterial(mouth, color: UIColor(red: 0.25, green: 0.10, blue: 0.08, alpha: 1), roughness: 0.6)
            node.addChildNode(mouth)
        }

        private func addLegs(fur: UIColor, to root: SCNNode) {
            for x in [-0.42, 0.42] {
                let leg = SCNNode(geometry: SCNCapsule(capRadius: 0.16, height: 0.75))
                applyMaterial(leg, color: fur, roughness: 0.75)
                leg.position = SCNVector3(Float(x), -1.05, 0.15)
                root.addChildNode(leg)
            }
        }

        private func addTail(kind: Pet.Kind, fur: UIColor, to root: SCNNode) {
            if kind == .rabbit || kind == .hamster {
                tail = SCNNode(geometry: SCNSphere(radius: kind == .rabbit ? 0.25 : 0.16))
                tail.position = SCNVector3(0.72, -0.45, -0.35)
            } else {
                tail = SCNNode(geometry: SCNCapsule(capRadius: 0.11, height: kind == .cat ? 1.15 : 0.82))
                tail.position = SCNVector3(0.85, -0.42, -0.25)
                tail.eulerAngles.z = -0.7
            }
            applyMaterial(tail, color: fur, roughness: 0.72)
            root.addChildNode(tail)
        }

        private func buildBowl() -> SCNNode {
            let root = SCNNode()
            let bowlNode = SCNNode(geometry: SCNCylinder(radius: 0.52, height: 0.26))
            applyMaterial(bowlNode, color: UIColor.systemBlue, roughness: 0.5)
            root.addChildNode(bowlNode)

            foodNodes = []
            for i in 0..<9 {
                let food = SCNNode(geometry: SCNSphere(radius: 0.075))
                applyMaterial(food, color: UIColor(red: 0.38, green: 0.20, blue: 0.08, alpha: 1), roughness: 0.9)
                let angle = Double(i) / 9.0 * Double.pi * 2
                food.position = SCNVector3(Float(cos(angle) * 0.28), 0.18, Float(sin(angle) * 0.18))
                root.addChildNode(food)
                foodNodes.append(food)
            }
            return root
        }

        private func buildShower() -> SCNNode {
            let node = SCNNode()
            let system = SCNParticleSystem()
            system.birthRate = 850
            system.particleLifeSpan = 1.25
            system.particleSize = 0.035
            system.particleColor = UIColor.systemCyan.withAlphaComponent(0.78)
            system.emitterShape = SCNCylinder(radius: 0.62, height: 0.05)
            system.particleVelocity = 2.8
            system.spreadingAngle = 8
            system.acceleration = SCNVector3(0, -4.5, 0)
            system.blendMode = .alpha
            node.addParticleSystem(system)
            return node
        }

        private func buildZZZ() -> SCNNode {
            let text = SCNText(string: "Zzz", extrusionDepth: 0.05)
            text.font = UIFont.systemFont(ofSize: 0.65, weight: .black)
            text.firstMaterial?.diffuse.contents = UIColor.systemPurple
            let node = SCNNode(geometry: text)
            node.scale = SCNVector3(0.55, 0.55, 0.55)
            return node
        }

        private func addRoomObjects(to root: SCNNode) {
            let rug = SCNNode(geometry: SCNCylinder(radius: 2.15, height: 0.035))
            rug.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.96, green: 0.80, blue: 0.84, alpha: 1)
            rug.scale = SCNVector3(1.0, 1.0, 0.55)
            rug.position = SCNVector3(0, -1.50, 0)
            root.addChildNode(rug)

            let bed = SCNNode(geometry: SCNBox(width: 1.55, height: 0.32, length: 1.15, chamferRadius: 0.22))
            bed.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.58, green: 0.42, blue: 0.86, alpha: 1)
            bed.position = SCNVector3(-2.25, -1.27, 0.4)
            root.addChildNode(bed)

            let cabinet = SCNNode(geometry: SCNBox(width: 1.25, height: 1.15, length: 0.65, chamferRadius: 0.12))
            cabinet.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.78, green: 0.55, blue: 0.32, alpha: 1)
            cabinet.position = SCNVector3(2.25, -0.98, -1.65)
            root.addChildNode(cabinet)
        }

        func perform(_ action: Pet3DAction) {
            guard action != currentAction else { return }
            currentAction = action
            petRoot.removeAllActions()
            head.removeAllActions()
            tail.removeAllActions()
            mouth.removeAllActions()
            ball.removeAllActions()
            zzz.removeAllActions()

            bowl.isHidden = true
            ball.isHidden = true
            shower.isHidden = true
            zzz.isHidden = true
            foodNodes.forEach { $0.isHidden = false }

            switch action {
            case .idle:
                startIdle()
            case .cuddling:
                tail.runAction(.repeatForever(.sequence([
                    .rotateBy(x: 0, y: 0, z: 0.55, duration: 0.14),
                    .rotateBy(x: 0, y: 0, z: -0.55, duration: 0.14)
                ])))
                petRoot.runAction(.sequence([
                    .scale(to: 1.08, duration: 0.22),
                    .scale(to: 1.0, duration: 0.22)
                ]))
            case .eating:
                bowl.isHidden = false
                let lean = SCNAction.move(to: SCNVector3(0.55, -0.32, 0.48), duration: 0.55)
                petRoot.runAction(lean)
                head.runAction(.repeatForever(.sequence([
                    .rotateTo(x: 0.46, y: 0, z: 0, duration: 0.22),
                    .rotateTo(x: 0.12, y: 0, z: 0, duration: 0.22)
                ])))
                for (index, food) in foodNodes.enumerated() {
                    food.runAction(.sequence([
                        .wait(duration: 0.55 + Double(index) * 0.20),
                        .scale(to: 0.01, duration: 0.14),
                        .hide()
                    ]))
                }
            case .showering:
                shower.isHidden = false
                petRoot.runAction(.repeatForever(.sequence([
                    .rotateBy(x: 0, y: 0.10, z: 0, duration: 0.35),
                    .rotateBy(x: 0, y: -0.10, z: 0, duration: 0.35)
                ])))
            case .playing:
                ball.isHidden = false
                let jump = SCNAction.sequence([
                    .move(to: SCNVector3(1.8, -1.0, 0.2), duration: 0.8),
                    .move(to: SCNVector3(-1.8, -1.0, 0.2), duration: 0.8)
                ])
                ball.runAction(.repeatForever(jump))
                petRoot.runAction(.repeatForever(.sequence([
                    .moveBy(x: 0.35, y: 0.22, z: 0, duration: 0.33),
                    .moveBy(x: -0.35, y: -0.22, z: 0, duration: 0.33)
                ])))
            case .sleeping:
                zzz.isHidden = false
                petRoot.runAction(.group([
                    .rotateTo(x: 0, y: 0, z: -1.35, duration: 0.65),
                    .move(to: SCNVector3(-1.85, -0.62, 0.38), duration: 0.65)
                ]))
                zzz.runAction(.repeatForever(.sequence([
                    .moveBy(x: 0, y: 0.25, z: 0, duration: 0.9),
                    .moveBy(x: 0, y: -0.25, z: 0, duration: 0.9)
                ])))
            }
        }

        private func startIdle() {
            petRoot.position = SCNVector3(0, -0.15, 0)
            petRoot.eulerAngles = SCNVector3Zero
            petRoot.scale = SCNVector3(1, 1, 1)
            head.eulerAngles = SCNVector3Zero
            tail.runAction(.repeatForever(.sequence([
                .rotateBy(x: 0, y: 0, z: 0.20, duration: 0.30),
                .rotateBy(x: 0, y: 0, z: -0.20, duration: 0.30)
            ])))
            petRoot.runAction(.repeatForever(.sequence([
                .moveBy(x: 0, y: 0.06, z: 0, duration: 0.85),
                .moveBy(x: 0, y: -0.06, z: 0, duration: 0.85)
            ])))
        }

        private func applyMaterial(_ node: SCNNode, color: UIColor, roughness: CGFloat) {
            let material = SCNMaterial()
            material.diffuse.contents = color
            material.roughness.contents = roughness
            material.metalness.contents = 0.05
            node.geometry?.materials = [material]
        }
    }
}
