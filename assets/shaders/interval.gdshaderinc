struct Interval {
	float tmin;
	float tmax;
};

Interval interval_default() {
	return Interval(0.0, 1000.0);
}

bool interval_surrounds(Interval interval, float t) {
	return interval.tmin < t && t < interval.tmax;
}

bool interval_contains(Interval interval, float t) {
	return interval.tmin <= t && t <= interval.tmax;
}

float interval_clamp(Interval interval, float t) {
	if (t < interval.tmin) { return interval.tmin; }
	if (t > interval.tmax) { return interval.tmax; }
	return t;
}