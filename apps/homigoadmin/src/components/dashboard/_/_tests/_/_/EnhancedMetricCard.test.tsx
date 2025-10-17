import React from 'react';
import { render, screen } from '@testing-library/react';
import { ThemeModeProvider } from '@/contexts/ThemeContext';
import { EnhancedMetricCard } from '@/components/dashboard/EnhancedDashboardComponents';

describe('EnhancedMetricCard', () => {
  const renderWithTheme = (component: React.ReactElement) => {
    return render(<ThemeModeProvider>{component}</ThemeModeProvider>);
  };

  it('renders metric card with title and value', () => {
    renderWithTheme(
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

  it('displays trend indicator correctly', () => {
    const { rerender } = render(
      <ThemeModeProvider>
        <EnhancedMetricCard
          title="Revenue"
          value="₹1000"
          trend="up"
          trendValue={15}
        />
      </ThemeModeProvider>
    );

    expect(screen.getByText(/15/)).toBeInTheDocument();

    rerender(
      <ThemeModeProvider>
        <EnhancedMetricCard
          title="Revenue"
          value="₹1000"
          trend="down"
          trendValue={5}
        />
      </ThemeModeProvider>
    );

    expect(screen.getByText(/5/)).toBeInTheDocument();
  });

  it('renders with custom color', () => {
    const { container } = render(
      <ThemeModeProvider>
        <EnhancedMetricCard
          title="Bookings"
          value="234"
          trend="up"
          trendValue={8}
          color="#10b981"
        />
      </ThemeModeProvider>
    );

    expect(container.firstChild).toBeInTheDocument();
  });
});
