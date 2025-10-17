import { render } from '@testing-library/react';
import { RevenueTrendChart } from '@/components/dashboard';

describe('RevenueTrendChart', () => {
  const mockData = [
    { date: '2025-01-01', revenue: 1000 },
    { date: '2025-01-02', revenue: 1500 },
  ];

  it('renders chart component', () => {
    const { container } = render(
      <RevenueTrendChart
        title="Revenue Trend"
        data={mockData}
        trend="up"
        trendValue={15}
      />
    );

    expect(container.firstChild).toBeInTheDocument();
  });

  it('displays title prop', () => {
    const { container } = render(
      <RevenueTrendChart
        title="Monthly Revenue"
        data={mockData}
        trend="up"
        trendValue={20}
      />
    );

    const title = container.querySelector('text');
    expect(title).toBeInTheDocument();
  });
});
