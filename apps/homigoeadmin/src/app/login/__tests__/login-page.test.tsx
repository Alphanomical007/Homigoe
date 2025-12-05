import React from 'react';
import { render, screen, waitFor } from '@testing-library/react';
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

const signInWithEmailAndPasswordMock = vi.fn();

vi.mock('@/lib/firebase', () => ({
  auth: { app: { name: 'test' } },
}));

vi.mock('firebase/auth', () => ({
  signInWithEmailAndPassword: (...args: unknown[]) => signInWithEmailAndPasswordMock(...args),
}));

describe('LoginPage', () => {
  beforeEach(() => {
    pushMock.mockReset();
  });

  it('shows validation error when email and password are missing', async () => {
    render(<LoginPage />);
    const user = userEvent.setup();

    await user.type(screen.getByLabelText(/email address/i), '   ');
  await user.type(screen.getByLabelText(/password/i, { selector: 'input' }), '   ');

    await user.click(screen.getByRole('button', { name: /sign in/i }));

  const alert = await screen.findByRole('alert');
  expect(alert).toHaveTextContent(/please enter both email and password/i);
    expect(pushMock).not.toHaveBeenCalled();
  });

  it('navigates to dashboard after successful demo login', async () => {
    const user = userEvent.setup();
    signInWithEmailAndPasswordMock.mockResolvedValueOnce({ user: { uid: '123' } });

    render(<LoginPage />);

    await user.type(screen.getByLabelText(/email address/i), 'demo@example.com');
    await user.type(screen.getByLabelText(/password/i, { selector: 'input' }), 'SuperSecure123');

    await user.click(screen.getByRole('button', { name: /sign in/i }));

    await waitFor(() => expect(signInWithEmailAndPasswordMock).toHaveBeenCalled(), { timeout: 2000 });
    expect(pushMock).toHaveBeenCalledWith('/');
  });
});
