# Averages the stats lines from the stats patch per game size (one size per mode).
# Skips menus and loading (under 100 commits a second) and the second after a size change.
/stats: game / {
	sub(/.*stats: game /, "")
	size = $1
	sub(/,$/, "", size)
	if ($2 < 100) { prev = ""; next }
	if (size != prev) { prev = size; next }
	if (!(size in n)) order[++sizes] = size
	n[size]++
	commits[size] += $2
	reads[size] += $4
	inplace[size] += $6
	swaps[size] += $8
	imports[size] += $10
	us[size] += $18
}
END {
	printf "%-10s %5s %8s %6s %7s %6s %8s %8s\n", "game", "secs", "commits", "reads", "inplace", "swaps", "imports", "us/frame"
	for (i = 1; i <= sizes; i++) {
		s = order[i]
		k = n[s]
		printf "%-10s %5d %8.0f %6.0f %7.0f %6.0f %8.1f %8.1f\n", s, k, commits[s] / k, reads[s] / k, inplace[s] / k, swaps[s] / k, imports[s] / k, us[s] / k
	}
}
