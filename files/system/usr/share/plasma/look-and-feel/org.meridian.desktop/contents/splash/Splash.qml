/*
    Meridian welcome splash, shown while Plasma loads after sign-in.
    The two halves of the Meridian arc draw upwards in the sunset colours,
    the sun lights up where they meet, then "Welcome to Meridian" fades in.
    ksplashqml closes this as soon as the desktop is ready, so the whole
    sequence finishes in about 1.5 seconds.
*/
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: "#0A0A0B"

    // Set by ksplashqml as Plasma starts; the animation keeps its own clock.
    property int stage

    // Animation speed set to "instant" in System Settings: show the finished frame.
    readonly property bool animate: Kirigami.Units.longDuration > 1

    // The mark is drawn on the same 168-unit grid as the meridian-start icon.
    readonly property real markSize: Math.round(height * 0.235)
    readonly property real unit: markSize / 168
    function m(v) { return (v - 44) * unit; }

    Column {
        anchors.centerIn: parent
        spacing: Math.round(root.height * 0.035)

        Item {
            id: mark
            width: root.markSize
            height: root.markSize
            anchors.horizontalCenter: parent.horizontalCenter

            Canvas {
                id: glow
                readonly property real r: 44 * root.unit
                width: r * 2
                height: r * 2
                x: root.m(128) - r
                y: root.m(66) - r
                opacity: root.animate ? 0 : 0.35
                scale: root.animate ? 0.6 : 1
                onWidthChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    var g = ctx.createRadialGradient(r, r, 0, r, r, r);
                    g.addColorStop(0, "rgba(251, 191, 36, 0.85)");
                    g.addColorStop(0.45, "rgba(249, 115, 22, 0.25)");
                    g.addColorStop(1, "rgba(249, 115, 22, 0)");
                    ctx.fillStyle = g;
                    ctx.fillRect(0, 0, width, height);
                }
            }

            Canvas {
                id: arc
                anchors.fill: parent
                property real progress: root.animate ? 0 : 1
                onProgressChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                // Draw the first t of a cubic curve (de Casteljau split).
                function half(ctx, p, alpha, t) {
                    function lerp(a, b) { return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]; }
                    var a = lerp(p[0], p[1]), b = lerp(p[1], p[2]), c = lerp(p[2], p[3]);
                    var d = lerp(a, b), e = lerp(b, c), f = lerp(d, e);
                    ctx.globalAlpha = alpha;
                    ctx.beginPath();
                    ctx.moveTo(root.m(p[0][0]), root.m(p[0][1]));
                    ctx.bezierCurveTo(root.m(a[0]), root.m(a[1]), root.m(d[0]), root.m(d[1]), root.m(f[0]), root.m(f[1]));
                    ctx.stroke();
                }

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    if (progress <= 0)
                        return;
                    var g = ctx.createLinearGradient(0, root.m(66), 0, root.m(196));
                    g.addColorStop(0, "#FBBF24");
                    g.addColorStop(0.5, "#F97316");
                    g.addColorStop(1, "#E11D48");
                    ctx.strokeStyle = g;
                    ctx.lineWidth = 10 * root.unit;
                    ctx.lineCap = "round";
                    half(ctx, [[64, 196], [64, 140], [80, 66], [128, 66]], 0.45, progress);
                    half(ctx, [[192, 196], [192, 140], [176, 66], [128, 66]], 1.0, progress);
                }
            }

            Rectangle {
                id: sun
                readonly property real r: 12 * root.unit
                width: r * 2
                height: r * 2
                radius: r
                x: root.m(128) - r
                y: root.m(66) - r
                color: "#FBBF24"
                scale: root.animate ? 0 : 1
            }
        }

        Text {
            id: welcome
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Welcome to Meridian"
            color: "#FAFAFA"
            font.pixelSize: Math.round(root.height * 0.047)
            font.weight: Font.Light
            font.letterSpacing: 0.5
            opacity: root.animate ? 0 : 1
            transform: Translate { id: lift; y: root.animate ? Math.round(root.height * 0.012) : 0 }
            Accessible.role: Accessible.StaticText
            Accessible.name: text
        }
    }

    SequentialAnimation {
        id: intro
        PauseAnimation { duration: 100 }
        ParallelAnimation {
            NumberAnimation {
                target: arc; property: "progress"; from: 0; to: 1; duration: 900
                easing.type: Easing.BezierSpline; easing.bezierCurve: [0.45, 0, 0.2, 1, 1, 1]
            }
            SequentialAnimation {
                PauseAnimation { duration: 750 }
                ParallelAnimation {
                    SequentialAnimation {
                        NumberAnimation { target: sun; property: "scale"; from: 0; to: 1.18; duration: 280; easing.type: Easing.OutCubic }
                        NumberAnimation { target: sun; property: "scale"; to: 1; duration: 220; easing.type: Easing.InOutQuad }
                    }
                    SequentialAnimation {
                        ParallelAnimation {
                            NumberAnimation { target: glow; property: "opacity"; from: 0; to: 0.9; duration: 280 }
                            NumberAnimation { target: glow; property: "scale"; from: 0.6; to: 1.4; duration: 280; easing.type: Easing.OutCubic }
                        }
                        ParallelAnimation {
                            NumberAnimation { target: glow; property: "opacity"; to: 0.35; duration: 560; easing.type: Easing.InOutQuad }
                            NumberAnimation { target: glow; property: "scale"; to: 1; duration: 560; easing.type: Easing.InOutQuad }
                        }
                    }
                    SequentialAnimation {
                        PauseAnimation { duration: 100 }
                        ParallelAnimation {
                            NumberAnimation { target: welcome; property: "opacity"; from: 0; to: 1; duration: 500; easing.type: Easing.OutCubic }
                            NumberAnimation { target: lift; property: "y"; to: 0; duration: 500; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        if (root.animate)
            intro.start();
    }
}
