// en combat, une lumière venue d'en haut et de côté détache la silhouette : un trait de pinceau chaud, jamais un halo régulier (à inclure après peinture)
vec3 contour(vec3 n, vec3 v) { float b = 1.0 - clamp(dot(n, v), 0.0, 1.0); return L(vec3(1.0, 0.58, 0.27)) * smoothstep(0.50, 0.74, b + (touche - 0.5) * 0.34) * smoothstep(-0.25, 0.55, n.y * 0.75 + n.x * 0.55) * melee * 0.62; }
