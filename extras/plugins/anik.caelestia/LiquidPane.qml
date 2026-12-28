import QtQuick

// The drawers' sheet of liquid glass (shaders/liquid.*). Hyprland blurs what
// is live behind it; this adds the refracting edge, the tint and the light.
// Rebuild after editing a shader:
//   for s in vert frag; do /usr/lib/qt6/bin/qsb --glsl "300 es,150,330" --hlsl 50 \
//     --msl 12 -o shaders/liquid.$s.qsb shaders/liquid.$s; done
Item {
  id: pane
  property real radius: 24
  property color tint: "transparent"
  property color smoke: "transparent"
  property color rim: "white"
  // Picture of the screen, and where this pane sits on it. Optional.
  property var backdrop: null
  property bool backdropReady: false
  property real lens: backdropReady ? 1 : 0
  // A card lying on this one (x, y, w, h), which must not show it through.
  property vector4d cut: Qt.vector4d(0, 0, 0, 0)
  property real cutRadius: 0
  property real cutAmount: 0
  property vector2d origin: Qt.vector2d(0, 0)
  property vector2d screenSize: Qt.vector2d(1920, 1080)
  property real bevel: 26
  property real bend: 46
  property real dim: 0.86   // keep equal to decoration.blur.brightness

  ShaderEffect {
    id: fx
    anchors.fill: parent
    visible: status !== ShaderEffect.Error && width > 0 && height > 0
    readonly property real radius: pane.radius
    readonly property real lens: pane.backdropReady ? pane.lens : 0
    readonly property vector4d cut: pane.cut
    readonly property real cutRadius: pane.cutRadius
    readonly property real cutAmount: pane.cutAmount
    readonly property real bevel: Math.min(pane.bevel, Math.min(width, height) / 2)
    readonly property real bend: pane.bend
    readonly property real dim: pane.dim
    readonly property vector2d size: Qt.vector2d(width, height)
    readonly property vector2d origin: pane.origin
    readonly property vector2d screenSize: pane.screenSize
    readonly property color tint: pane.tint
    readonly property color smoke: pane.smoke
    readonly property color rim: pane.rim
    readonly property var backdrop: pane.backdrop
    vertexShader: Qt.resolvedUrl("shaders/liquid.vert.qsb")
    fragmentShader: Qt.resolvedUrl("shaders/liquid.frag.qsb")
  }

  // Should the shader ever fail to load, a plain tinted pane stands in.
  Rectangle {
    anchors.fill: parent
    visible: fx.status === ShaderEffect.Error
    radius: pane.radius
    color: Qt.rgba(pane.smoke.r, pane.smoke.g, pane.smoke.b, 0.7)
    border.width: 1
    border.color: Qt.rgba(pane.rim.r, pane.rim.g, pane.rim.b, 0.3)
  }
}
