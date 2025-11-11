package main

import rl "vendor:raylib"
import "core:math"
import "core:fmt"

POINTS_AROUND_CIRCLE :: 30

RADIUS :: 50.0

EPSILON :: 0.0001

cross2d :: proc(vecA: rl.Vector2, vecB: rl.Vector2) -> f32 {
    return vecA.x * vecB.y - vecA.y * vecB.x
}

is_convex :: proc(prev: rl.Vector2, curr: rl.Vector2, next: rl.Vector2) -> bool {
    a := next - curr
    b := prev - curr
    return cross2d(a, b) > EPSILON
}

is_ear :: proc(prev: rl.Vector2, curr: rl.Vector2, next: rl.Vector2, points: [dynamic]rl.Vector2) -> bool {
    if !is_convex(prev, curr, next) do return false

    for point in points {
        if point != prev && point != curr && point != next {
            if rl.CheckCollisionPointTriangle(point, prev, curr, next) do return false
        }
    }
    return true
}

earcut_triangulation :: proc(points: [POINTS_AROUND_CIRCLE]rl.Vector2) -> [dynamic]rl.Vector2 {
    working: [dynamic]rl.Vector2
    triangles: [dynamic]rl.Vector2
    i := 0
    for point in points {
        append(&working, point)
    }
    full_cycle_without_removal := 0
    for len(working) > 3 {
        prev: rl.Vector2
        if i == 0 {
            prev = working[len(working) - 1]
        }
        else {
            prev = working[i-1]
        }
        
        curr := working[i]
        next := working[i+1]

        if is_ear(prev, curr, next, working) {
            append(&triangles, prev, curr, next)
            ordered_remove(&working, i)
            i = 0
            full_cycle_without_removal = 0
        } else {
            i += 1
            full_cycle_without_removal += 1

            if i >= len(working) { i = 0 }
            if full_cycle_without_removal >= len(working) {
                fmt.println("no ear found polygon may be malformed")
                break
            }
        }
    }

    if len(working) == 3 {
        append(&triangles, working[0], working[1], working[2])
    }

    return triangles
}

compute_triangles :: proc(triangles: [dynamic]rl.Vector2) -> [dynamic]rl.Vector2 {
    center_point: rl.Vector2 = {400, 400}
    points: [POINTS_AROUND_CIRCLE]rl.Vector2
    for k: f32 = POINTS_AROUND_CIRCLE - 1; k >= 0; k = k - 1 {
        currPoint: rl.Vector2
        currPoint.x = center_point.x + RADIUS * math.cos_f32((f32(2)*k*f32(math.PI)/POINTS_AROUND_CIRCLE))
        currPoint.y = center_point.y + RADIUS * math.sin_f32((f32(2)*k*f32(math.PI)/POINTS_AROUND_CIRCLE))
        points[int(k)] = currPoint
    }
    triangles := earcut_triangulation(points)
    return triangles
}

computed := false
triangles: [dynamic]rl.Vector2
main :: proc() {
    rl.InitWindow(800, 800, "Spline Triangulation Demo")
    rl.SetTargetFPS(120)
    for !rl.WindowShouldClose() {
        rl.BeginDrawing()
        rl.ClearBackground(rl.BLUE)
        if !computed {
            triangles = compute_triangles(triangles)
        }
        for t := 0; t < len(triangles); t = t + 3 {
            rl.DrawTriangle(triangles[t+1], triangles[t], triangles[t+2], rl.RED)
        }
        computed = true
        rl.EndDrawing()
    }
    
    rl.CloseWindow()
}
