import React from 'react';
import { render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { EnhancedMetricCard } from '@/components/dashboard';

describe('EnhancedMetricCard', () => {
  it('renders metric card with title and value', () => {
    const { getByText } = render(
      <EnhancedMetricCard
        title="Total Revenue"
        value="₹45,200"
        trend="up"
        trendValue="12.5%"
      />
    );

    expect(getByText('Total Revenue')).toBeInTheDocument();
    expect(getByText('₹45,200')).toBeInTheDocument();
  });

  it('displays trend indicator', () => {
    const { container } = render(
      <EnhancedMetricCard
        title="Revenue"
        value="₹100"
        trend="up"
        trendValue="15%"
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
        trendValue="-5%"
      />
    );

    const card = container.firstChild;
    expect(card).toHaveStyle('border-color');
  });
});
