'use client';

import { useCallback, useEffect, useState } from 'react';
import { Booking, BookingService } from '../services/userService';

type BookingStatusKey = 'Pending' | 'Active' | 'Completed' | 'Canceled';

interface BookingTotals {
	all: number;
	pending: number;
	confirmed: number;
	inProgress: number;
	completed: number;
	cancelled: number;
	active: number;
}

interface RevenueSnapshot {
	total: number;
	averageValue: number | null;
	lastThirtyDays: number;
}

interface OperationsSnapshot {
	completionRate: number | null;
	averageHandleHours: number | null;
	overdue: number;
	unassigned: number;
}

export interface BookingTrendPoint {
	date: string;
	total: number;
	revenue: number;
}

export interface BookingHeatmapPoint {
	hourLabel: string;
	pending: number;
	inProgress: number;
}

export interface BookingRiskSnapshot {
	highValueAtRisk: number;
	overdueValue: number;
	unassignedToday: number;
	upcoming24h: number;
}

export interface ServiceMixDatum {
	category: string;
	count: number;
}

export interface BookingInsights {
	totals: BookingTotals;
	revenue: RevenueSnapshot;
	operations: OperationsSnapshot;
	serviceMix: ServiceMixDatum[];
	trend: BookingTrendPoint[];
	queueHeatmap: BookingHeatmapPoint[];
	risk: BookingRiskSnapshot;
	lastUpdated: Date | null;
}

const INITIAL_INSIGHTS: BookingInsights = {
	totals: {
		all: 0,
		pending: 0,
		confirmed: 0,
		inProgress: 0,
		completed: 0,
		cancelled: 0,
		active: 0,
	},
	revenue: {
		total: 0,
		averageValue: null,
		lastThirtyDays: 0,
	},
	operations: {
		completionRate: null,
		averageHandleHours: null,
		overdue: 0,
		unassigned: 0,
	},
	serviceMix: [],
	trend: [],
	queueHeatmap: [],
	risk: {
		highValueAtRisk: 0,
		overdueValue: 0,
		unassignedToday: 0,
		upcoming24h: 0,
	},
	lastUpdated: null,
};

const getBookingValue = (booking: Booking): number => {
	const amount = booking.price ?? 0;
	return Number.isFinite(amount) ? amount : 0;
};

const DAYS_IN_MS = 1000 * 60 * 60 * 24;
const THIRTY_DAYS_MS = DAYS_IN_MS * 30;

const buildInsights = (bookings: Booking[]): BookingInsights => {
	if (!bookings.length) {
		return {
			...INITIAL_INSIGHTS,
			lastUpdated: new Date(),
		};
	}

	const totals: BookingTotals = {
		all: bookings.length,
		pending: 0,
		confirmed: 0,
		inProgress: 0,
		completed: 0,
		cancelled: 0,
		active: 0,
	};

	let revenueTotal = 0;
	let lastThirtyDaysRevenue = 0;
	let overdue = 0;
	let unassigned = 0;
	let completedCount = 0;
	const handleDurations: number[] = [];
	const now = Date.now();
	const serviceCounts = new Map<string, number>();
	const trendMap = new Map<string, { total: number; revenue: number }>();
	const heatmapBuckets = new Map<number, { pending: number; inProgress: number }>();
	const risk: BookingRiskSnapshot = {
		highValueAtRisk: 0,
		overdueValue: 0,
		unassignedToday: 0,
		upcoming24h: 0,
	};
	const todayMidnight = new Date();
	todayMidnight.setHours(0, 0, 0, 0);
	const tomorrow = new Date(todayMidnight.getTime() + DAYS_IN_MS);
	const next24h = now + DAYS_IN_MS;
	const HIGH_VALUE_THRESHOLD = 5000;

	bookings.forEach((booking) => {
		const status = booking.status as BookingStatusKey;
		switch (status) {
			case 'Pending':
				totals.pending += 1;
				break;
			case 'Active':
				totals.active += 1;
				totals.inProgress += 1;
				break;
			case 'Completed':
				totals.completed += 1;
				completedCount += 1;
				break;
			case 'Canceled':
				totals.cancelled += 1;
				break;
			default:
				break;
		}

		const amount = getBookingValue(booking);
		revenueTotal += amount;

		const scheduledOrCreated = booking.scheduledDate ?? booking.createdAt ?? new Date();
		const dayKey = scheduledOrCreated.toISOString().slice(0, 10);
		const trendEntry = trendMap.get(dayKey) ?? { total: 0, revenue: 0 };
		trendEntry.total += 1;
		trendEntry.revenue += amount;
		trendMap.set(dayKey, trendEntry);

		const scheduledHour = scheduledOrCreated.getHours();
		const heatBucket = heatmapBuckets.get(scheduledHour) ?? { pending: 0, inProgress: 0 };
		if (booking.status === 'Pending' || booking.status === 'Active') {
			heatBucket.pending += 1;
		}
		if (booking.status === 'Active') {
			heatBucket.inProgress += 1;
		}
		heatmapBuckets.set(scheduledHour, heatBucket);

		if (booking.scheduledDate && now - booking.scheduledDate.getTime() <= THIRTY_DAYS_MS) {
			lastThirtyDaysRevenue += amount;
		}

		if (!booking.providerId) {
			unassigned += 1;
			if (
				booking.scheduledDate &&
				booking.scheduledDate >= todayMidnight &&
				booking.scheduledDate < tomorrow
			) {
				risk.unassignedToday += 1;
			}
		}

		if (
			booking.scheduledDate &&
			booking.scheduledDate.getTime() < now &&
			booking.status !== 'Completed' &&
			booking.status !== 'Canceled'
		) {
			overdue += 1;
			risk.overdueValue += amount;
		}

		if (booking.status === 'Completed' && booking.createdAt) {
			const end = booking.updatedAt ?? booking.scheduledDate ?? new Date();
			if (end) {
				const duration = Math.max(0, end.getTime() - booking.createdAt.getTime());
				handleDurations.push(duration);
			}
		}

		const category = booking.serviceCategory || booking.service || 'Other';
		serviceCounts.set(category, (serviceCounts.get(category) ?? 0) + 1);

		if (
			booking.scheduledDate &&
			booking.status !== 'Completed' &&
			booking.status !== 'Canceled'
		) {
			const scheduledTime = booking.scheduledDate.getTime();
			if (scheduledTime >= now && scheduledTime <= next24h) {
				risk.upcoming24h += 1;
				if (amount >= HIGH_VALUE_THRESHOLD) {
					risk.highValueAtRisk += 1;
				}
			}
		}
	});

	const completionRate = bookings.length ? completedCount / bookings.length : null;
	const averageHandleHours = handleDurations.length
		? handleDurations.reduce((sum, duration) => sum + duration, 0) / handleDurations.length / (1000 * 60 * 60)
		: null;

	const serviceMix = Array.from(serviceCounts.entries())
		.sort((a, b) => b[1] - a[1])
		.slice(0, 5)
		.map(([category, count]) => ({ category, count }));

	const trend = Array.from(trendMap.entries())
		.sort((a, b) => a[0].localeCompare(b[0]))
		.slice(-14)
		.map(([date, data]) => ({
			date,
			total: data.total,
			revenue: Number(data.revenue.toFixed(2)),
		}));

	const queueHeatmap = Array.from(heatmapBuckets.entries())
		.sort((a, b) => a[0] - b[0])
		.map(([hour, counts]) => ({
			hourLabel: `${hour.toString().padStart(2, '0')}:00`,
			pending: counts.pending,
			inProgress: counts.inProgress,
		}));

	return {
		totals,
		revenue: {
			total: Number(revenueTotal.toFixed(2)),
			averageValue: bookings.length ? Number((revenueTotal / bookings.length).toFixed(2)) : null,
			lastThirtyDays: Number(lastThirtyDaysRevenue.toFixed(2)),
		},
		operations: {
			completionRate,
			averageHandleHours,
			overdue,
			unassigned,
		},
		serviceMix,
		trend,
		queueHeatmap,
		risk,
		lastUpdated: new Date(),
	};
};

export const useBookingInsights = () => {
	const [stats, setStats] = useState<BookingInsights>(INITIAL_INSIGHTS);
	const [loading, setLoading] = useState(true);
	const [error, setError] = useState<string | null>(null);

	const refresh = useCallback(async () => {
		setLoading(true);
		setError(null);
		try {
			const bookings = await BookingService.getAllBookings();
			setStats(buildInsights(bookings));
		} catch (insightsError) {
			console.error('Failed to load booking insights', insightsError);
			setError(insightsError instanceof Error ? insightsError.message : 'Unable to load booking insights');
			setStats(INITIAL_INSIGHTS);
		} finally {
			setLoading(false);
		}
	}, []);

	useEffect(() => {
		void refresh();
	}, [refresh]);

	return { stats, loading, error, refresh } as const;
};