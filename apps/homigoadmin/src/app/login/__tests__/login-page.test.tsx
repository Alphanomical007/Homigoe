import React from 'react';
import { render } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import LoginPage from '../page';
import { vi } from 'vitest';

const pushMock = vi.fn();

vi.mock('next/navigation', () => ({
  useRouter: () => ({
    push: pushMock,
  }),
}));

vi.mock('@/contexts/AuthContext', () => ({
  useAuth: () => ({ user: null }),
}));

vi.mock('@/lib/firebase', () => ({
  auth: null,
}));

vi.mock('firebase/auth', () => ({
  signInWithEmailAndPassword: vi.fn(),
}));

describe('LoginPage', () => {
  beforeEach(() => {
    pushMock.mockReset();
  });

  it('shows validation error when email and password are missing', async () => {
    const { getByLabelText, getByRole, findByText } = render(<LoginPage />);
    const user = userEvent.setup();

    await user.type(getByLabelText(/email address/i), '   ');
    await user.type(getByLabelText(/password/i), '   ');

    await user.click(getByRole('button', { name: /sign in/i }));

    const alert = await findByText(/please enter both email and password/i);
    expect(alert).toBeInTheDocument();
    expect(pushMock).not.toHaveBeenCalled();
  });

  it('navigates to dashboard after successful demo login', async () => {
    const user = userEvent.setup();

    const { getByLabelText, getByRole } = render(<LoginPage />);

    await user.type(getByLabelText(/email address/i), 'demo@example.com');
    await user.type(getByLabelText(/password/i), 'SuperSecure123');

    await user.click(getByRole('button', { name: /sign in/i }));

    expect(pushMock).toHaveBeenCalledWith('/');
  });
});
