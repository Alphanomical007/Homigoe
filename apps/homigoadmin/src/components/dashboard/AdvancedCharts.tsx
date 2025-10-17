import React from 'react';
import {
  BarChart,
  Bar,
  AreaChart,
  Area,
  LineChart,
  Line,
  ScatterChart,
  Scatter,
  ComposedChart,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
  Cell,
} from 'recharts';
import {
  Card,
  CardContent,
  CardHeader,
  Box,
  Typography,
  Paper,
  useTheme,
} from '@mui/material';
import { TrendingUp, TrendingDown } from 'react-feather';

interface AdvancedChartProps {
  title: string;
  description?: string;
  data: any[];
  height?: number;
  showLegend?: boolean;
  showTooltip?: boolean;
}

interface RevenueTrendProps extends AdvancedChartProps {
  trend?: 'up' | 'down';
  trendValue?: number;
}

/**
 * Revenue trend area chart with gradient
 */
export const RevenueTrendChart: React.FC<RevenueTrendProps> = ({
  title,
  description,
  data,
  height = 400,
  trend = 'up',
  trendValue = 12.5,
}) => {
  const theme = useTheme();

  return (
    <Card>
      <CardHeader
        title={title}
        subheader={description}
        action={
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            {trend === 'up' ? (
              <TrendingUp size={20} style={{ color: '#16a34a' }} />
            ) : (
              <TrendingDown size={20} style={{ color: '#dc2626' }} />
            )}
            <Typography
              variant="body2"
              sx={{
                color: trend === 'up' ? '#16a34a' : '#dc2626',
                fontWeight: 'bold',
              }}
            >
              {trend === 'up' ? '+' : '-'}{trendValue}%
            </Typography>
          </Box>
        }
      />
      <CardContent>
        <ResponsiveContainer width="100%" height={height}>
          <AreaChart data={data}>
            <defs>
              <linearGradient id="colorRevenue" x1="0" y1="0" x2="0" y2="1">
                <stop offset="5%" stopColor="#2563eb" stopOpacity={0.8} />
                <stop offset="95%" stopColor="#2563eb" stopOpacity={0.1} />
              </linearGradient>
            </defs>
            <CartesianGrid strokeDasharray="3 3" stroke={theme.palette.divider} />
            <XAxis dataKey="name" stroke={theme.palette.text.secondary} />
            <YAxis stroke={theme.palette.text.secondary} />
            <Tooltip
              contentStyle={{
                backgroundColor: theme.palette.background.paper,
                border: `1px solid ${theme.palette.divider}`,
                borderRadius: 8,
              }}
            />
            <Area
              type="monotone"
              dataKey="value"
              stroke="#2563eb"
              strokeWidth={2}
              fillOpacity={1}
              fill="url(#colorRevenue)"
            />
          </AreaChart>
        </ResponsiveContainer>
      </CardContent>
    </Card>
  );
};

interface BarChartProps extends AdvancedChartProps {
  dataKey: string;
  color?: string;
  barRadius?: number;
}

/**
 * Customizable bar chart
 */
export const CustomBarChart: React.FC<BarChartProps> = ({
  title,
  description,
  data,
  height = 350,
  dataKey,
  color = '#8b5cf6',
  barRadius = 8,
}) => {
  const theme = useTheme();

  return (
    <Card>
      <CardHeader title={title} subheader={description} />
      <CardContent>
        <ResponsiveContainer width="100%" height={height}>
          <BarChart data={data}>
            <CartesianGrid strokeDasharray="3 3" stroke={theme.palette.divider} />
            <XAxis dataKey="name" stroke={theme.palette.text.secondary} />
            <YAxis stroke={theme.palette.text.secondary} />
            <Tooltip
              contentStyle={{
                backgroundColor: theme.palette.background.paper,
                border: `1px solid ${theme.palette.divider}`,
                borderRadius: 8,
              }}
            />
            <Bar
              dataKey={dataKey}
              fill={color}
              radius={[barRadius, barRadius, 0, 0]}
            >
              {data.map((entry, index) => (
                <Cell key={`cell-${index}`} fill={color} />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </CardContent>
    </Card>
  );
};

interface ComparisonChartProps extends AdvancedChartProps {
  dataKeys: Array<{ key: string; color: string; name: string }>;
}

/**
 * Multi-series comparison chart
 */
export const ComparisonChart: React.FC<ComparisonChartProps> = ({
  title,
  description,
  data,
  height = 350,
  dataKeys,
}) => {
  const theme = useTheme();

  return (
    <Card>
      <CardHeader title={title} subheader={description} />
      <CardContent>
        <ResponsiveContainer width="100%" height={height}>
          <LineChart data={data}>
            <CartesianGrid strokeDasharray="3 3" stroke={theme.palette.divider} />
            <XAxis dataKey="name" stroke={theme.palette.text.secondary} />
            <YAxis stroke={theme.palette.text.secondary} />
            <Tooltip
              contentStyle={{
                backgroundColor: theme.palette.background.paper,
                border: `1px solid ${theme.palette.divider}`,
                borderRadius: 8,
              }}
            />
            <Legend />
            {dataKeys.map((item) => (
              <Line
                key={item.key}
                type="monotone"
                dataKey={item.key}
                stroke={item.color}
                strokeWidth={2}
                dot={{ r: 4 }}
                activeDot={{ r: 6 }}
                name={item.name}
              />
            ))}
          </LineChart>
        </ResponsiveContainer>
      </CardContent>
    </Card>
  );
};

interface DistributionChartProps extends AdvancedChartProps {
  colors?: string[];
}

/**
 * Horizontal bar chart for distribution
 */
export const DistributionChart: React.FC<DistributionChartProps> = ({
  title,
  description,
  data,
  height = 300,
  colors = ['#2563eb', '#8b5cf6', '#10b981', '#f59e0b', '#ef4444'],
}) => {
  const theme = useTheme();

  return (
    <Card>
      <CardHeader title={title} subheader={description} />
      <CardContent>
        <ResponsiveContainer width="100%" height={height}>
          <BarChart
            data={data}
            layout="vertical"
            margin={{ top: 5, right: 30, left: 250, bottom: 5 }}
          >
            <CartesianGrid strokeDasharray="3 3" stroke={theme.palette.divider} />
            <XAxis type="number" stroke={theme.palette.text.secondary} />
            <YAxis dataKey="name" type="category" stroke={theme.palette.text.secondary} />
            <Tooltip
              contentStyle={{
                backgroundColor: theme.palette.background.paper,
                border: `1px solid ${theme.palette.divider}`,
                borderRadius: 8,
              }}
            />
            <Bar dataKey="value" fill="#2563eb" radius={[0, 8, 8, 0]}>
              {data.map((entry, index) => (
                <Cell key={`cell-${index}`} fill={colors[index % colors.length]} />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </CardContent>
    </Card>
  );
};

/**
 * Performance metrics summary card
 */
export const PerformanceMetrics: React.FC<{
  title: string;
  metrics: Array<{ label: string; value: string | number; unit?: string; trend?: 'up' | 'down' }>;
}> = ({ title, metrics }) => {
  return (
    <Card>
      <CardHeader title={title} />
      <CardContent>
        <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 2 }}>
          {metrics.map((metric, idx) => (
            <Paper key={idx} sx={{ p: 2, backgroundColor: '#f8fafc', borderRadius: 2 }} elevation={0}>
              <Typography variant="caption" color="textSecondary" sx={{ display: 'block', mb: 1 }}>
                {metric.label}
              </Typography>
              <Box sx={{ display: 'flex', alignItems: 'baseline', gap: 1 }}>
                <Typography variant="h6" sx={{ fontWeight: 'bold' }}>
                  {metric.value}
                </Typography>
                {metric.unit && (
                  <Typography variant="body2" color="textSecondary">
                    {metric.unit}
                  </Typography>
                )}
                {metric.trend && (
                  <Box
                    sx={{
                      display: 'flex',
                      alignItems: 'center',
                      gap: 0.25,
                      ml: 'auto',
                      color: metric.trend === 'up' ? '#16a34a' : '#dc2626',
                    }}
                  >
                    {metric.trend === 'up' ? (
                      <TrendingUp size={16} />
                    ) : (
                      <TrendingDown size={16} />
                    )}
                  </Box>
                )}
              </Box>
            </Paper>
          ))}
        </Box>
      </CardContent>
    </Card>
  );
};
