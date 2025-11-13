import React from 'react';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { vi } from 'vitest';
import AdminNotificationComposer from '@/components/admin/AdminNotificationComposer';

const sendBroadcastMock = vi.fn();

vi.mock('@/services/adminNotificationService', () => ({
  AdminNotificationService: {
    sendBroadcast: (...args: unknown[]) => sendBroadcastMock(...args),
  },
}));

describe('AdminNotificationComposer', () => {
  beforeEach(() => {
    sendBroadcastMock.mockReset();
    sendBroadcastMock.mockResolvedValue({ audience: ['providers'], delivered: 2 });
  });

  it('shows error when metadata JSON is invalid', async () => {
    render(<AdminNotificationComposer />);

    const sendButton = screen.getByRole('button', { name: /send notification/i });

    await userEvent.type(screen.getByLabelText(/title/i), 'System Maintenance');
    await userEvent.type(screen.getByLabelText(/^message/i), 'Maintenance starts at 11pm.');
    fireEvent.change(screen.getByLabelText(/metadata/i), { target: { value: '{' } });

    await waitFor(() => expect(sendButton).toBeEnabled());

    await userEvent.click(sendButton);

    expect(sendBroadcastMock).not.toHaveBeenCalled();
    expect(screen.getByText(/metadata must be valid json/i)).toBeInTheDocument();
  });

  it('submits notification payload', async () => {
    render(<AdminNotificationComposer />);

    const sendButton = screen.getByRole('button', { name: /send notification/i });

    await userEvent.type(screen.getByLabelText(/title/i), 'System Maintenance');
    await userEvent.type(screen.getByLabelText(/^message/i), 'Maintenance starts at 11pm.');

    await waitFor(() => expect(sendButton).toBeEnabled());

    await userEvent.click(sendButton);

    await waitFor(() => {
      expect(sendBroadcastMock).toHaveBeenCalledWith({
        title: 'System Maintenance',
        body: 'Maintenance starts at 11pm.',
        target: ['providers'],
        metadata: undefined,
      });
    });
  });

  it('allows selecting all audiences', async () => {
    render(<AdminNotificationComposer />);

    const sendButton = screen.getByRole('button', { name: /send notification/i });
    const select = screen.getByLabelText(/audience/i);
    fireEvent.mouseDown(select);

    const allOption = await screen.findByRole('option', { name: /all users/i });
    await userEvent.click(allOption);
    await userEvent.keyboard('{Escape}');

    await userEvent.type(screen.getByLabelText(/title/i), 'All Hands');
    await userEvent.type(screen.getByLabelText(/^message/i), 'Global system alert');

    await waitFor(() => expect(sendButton).toBeEnabled());

    await userEvent.click(sendButton);

    await waitFor(() => {
      expect(sendBroadcastMock).toHaveBeenCalledWith({
        title: 'All Hands',
        body: 'Global system alert',
        target: ['all'],
        metadata: undefined,
      });
    });
  });
});
