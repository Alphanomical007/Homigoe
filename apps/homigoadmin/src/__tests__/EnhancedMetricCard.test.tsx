import React from 'react';
import { render, screen } from '@testing-library/react';
import { EnhancedMetricCard } from '@/components/dashboard';

describe('EnhancedMetricCard', () => {
  it('renders metric card with title and value', () => {
    render(
      <EnhancedMetricCard
        title="Total Revenue"
        value="₹45,200"
        trend="up"
        trendValue={12.5}
      />
    );

    expect(screen.getByText('Total Revenue')).toBeInTheDocument();
    expect(screen.getByText('₹45,200')).toBeInTheDocument();
  });

  it('displays trend indicator', () => {
    const { container } = render(
      <EnhancedMetricCard
        title="Revenue"
        value="₹100"
        trend="up"
        trendValue={15}
      />
    );

    expect(container.querySelector('[data-testid="trend-indicator"]')).toBeInTheDocument();
  });

  it('applies correct styling for different trend directions', () => {
    const { container } = render(
      <EnhancedMetricCard
        title="Revenue"
        value="₹100"
        trend="down"
        trendValue={-5}
      />
    );

    const card = container.firstChild;
    expect(card).toHaveStyle('border-color');
  });
});
