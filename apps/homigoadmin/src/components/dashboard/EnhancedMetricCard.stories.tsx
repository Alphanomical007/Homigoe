import type { Meta, StoryObj } from '@storybook/react';
import { EnhancedMetricCard } from '@/components/dashboard';

const meta = {
  title: 'Dashboard/EnhancedMetricCard',
  component: EnhancedMetricCard,
  parameters: {
    layout: 'centered',
  },
  tags: ['autodocs'],
} satisfies Meta<typeof EnhancedMetricCard>;

export default meta;
type Story = StoryObj<typeof meta>;

export const UpTrend: Story = {
  args: {
    title: 'Total Revenue',
    value: '₹45,200',
    trend: 'up',
    trendValue: 12.5,
  },
};

export const DownTrend: Story = {
  args: {
    title: 'Active Bookings',
    value: '23',
    trend: 'down',
    trendValue: -5,
  },
};

export const NeutralTrend: Story = {
  args: {
    title: 'Online Providers',
    value: '47',
    trend: 'neutral',
    trendValue: 0,
  },
};
