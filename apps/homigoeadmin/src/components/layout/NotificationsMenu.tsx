import React, { useState, useEffect } from 'react';
import {
    IconButton,
    Badge,
    Menu,
    MenuItem,
    ListItemText,
    ListItemIcon,
    Typography,
    Box,
    Divider,
    Button,
    Tooltip,
    Avatar,
    Popover,
    List,
    ListItem,
    ListItemAvatar,
    ListItemButton,
    useTheme,
    alpha,
} from '@mui/material';
import {
    Notifications as NotificationsIcon,
    Assignment as AssignmentIcon,
    Gavel as GavelIcon,
    AccessTime as AccessTimeIcon,
    Circle as CircleIcon,
    DoneAll as DoneAllIcon,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import { BookingService, DisputeService, Booking, Dispute } from '@/services/userService';

interface NotificationItem {
    id: string;
    type: 'booking' | 'dispute';
    title: string;
    subtitle: string;
    timestamp: Date;
    link: string;
    read: boolean;
}

// Helper to format "time ago"
const formatTimeAgo = (date: Date) => {
    const now = new Date();
    const diffInSeconds = Math.floor((now.getTime() - date.getTime()) / 1000);

    if (diffInSeconds < 60) return 'Just now';
    const diffInMinutes = Math.floor(diffInSeconds / 60);
    if (diffInMinutes < 60) return `${diffInMinutes}m ago`;
    const diffInHours = Math.floor(diffInMinutes / 60);
    if (diffInHours < 24) return `${diffInHours}h ago`;
    const diffInDays = Math.floor(diffInHours / 24);
    return `${diffInDays}d ago`;
};

const NotificationsMenu: React.FC = () => {
    const theme = useTheme();
    const router = useRouter();
    const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
    const [notifications, setNotifications] = useState<NotificationItem[]>([]);
    const [loading, setLoading] = useState(false);

    // Mock "read" state logic for demonstration
    // Real app would likely persist this or base it on "status"
    const unreadCount = notifications.filter(n => !n.read).length;

    const open = Boolean(anchorEl);

    const fetchNotifications = React.useCallback(async () => {
        setLoading(true);
        try {
            // Fetch recent pending bookings
            const { data: bookings } = await BookingService.getBookings({
                page: 0,
                pageSize: 5,
                status: 'Pending',
            });

            // Fetch recent active disputes
            const { data: disputes } = await DisputeService.getDisputes({
                page: 0,
                pageSize: 5,
                status: 'Pending',
            });

            const combined: NotificationItem[] = [
                ...bookings.map((b: Booking) => ({
                    id: b.id,
                    type: 'booking' as const,
                    title: `New Booking`,
                    subtitle: `${b.service} - ${b.customerName}`,
                    timestamp: new Date(b.createdAt),
                    link: '/bookings?status=Pending',
                    read: false, // In a real app, this would come from DB
                })),
                ...disputes.map((d: Dispute) => ({
                    id: d.id,
                    type: 'dispute' as const,
                    title: `Dispute Raised`,
                    subtitle: `Booking #${d.bookingId?.slice(-6) ?? 'N/A'}`,
                    timestamp: new Date(d.createdAt),
                    link: '/disputes?status=Pending',
                    read: false,
                })),
            ].sort((a, b) => b.timestamp.getTime() - a.timestamp.getTime()).slice(0, 10);

            setNotifications(combined);
        } catch (error) {
            console.error('Failed to load notifications', error);
        } finally {
            setLoading(false);
        }
    }, []);

    useEffect(() => {
        fetchNotifications();
        const interval = setInterval(fetchNotifications, 60000); // 1 min refresh
        return () => clearInterval(interval);
    }, [fetchNotifications]);

    const handleClick = (event: React.MouseEvent<HTMLElement>) => {
        setAnchorEl(event.currentTarget);
    };

    const handleClose = () => {
        setAnchorEl(null);
    };

    const handleItemClick = (link: string) => {
        router.push(link);
        handleClose();
    };

    const handleMarkAllRead = () => {
        setNotifications(prev => prev.map(n => ({ ...n, read: true })));
    };

    return (
        <>
            <Tooltip title="Notifications">
                <IconButton
                    onClick={handleClick}
                    sx={{
                        mr: 1,
                        color: 'inherit',
                        transition: 'all 0.2s',
                        '&:hover': {
                            backgroundColor: alpha(theme.palette.primary.main, 0.08),
                            transform: 'scale(1.05)',
                        },
                    }}
                >
                    <Badge
                        badgeContent={unreadCount}
                        color="error"
                        variant="dot" // Cleaner "dot" look for premium feel, or standard for numbers
                        invisible={unreadCount === 0}
                        sx={{
                            '& .MuiBadge-badge': {
                                backgroundColor: '#ff4d4f',
                                boxShadow: `0 0 0 2px ${theme.palette.background.paper}`,
                            }
                        }}
                    >
                        <NotificationsIcon />
                    </Badge>
                </IconButton>
            </Tooltip>

            <Popover
                anchorEl={anchorEl}
                open={open}
                onClose={handleClose}
                transformOrigin={{ horizontal: 'right', vertical: 'top' }}
                anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
                PaperProps={{
                    elevation: 0,
                    sx: {
                        width: 380,
                        mt: 1.5,
                        mr: 1,
                        overflow: 'hidden',
                        boxShadow: '0px 10px 40px -10px rgba(0,0,0,0.15), 0px 2px 10px rgba(0,0,0,0.05)',
                        border: `1px solid ${alpha(theme.palette.divider, 0.6)}`,
                        borderRadius: 3,
                    },
                }}
            >
                {/* Header */}
                <Box
                    sx={{
                        p: 2,
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'space-between',
                        bgcolor: alpha(theme.palette.background.default, 0.5),
                        borderBottom: `1px solid ${theme.palette.divider}`
                    }}
                >
                    <Typography variant="h6" fontSize="1.05rem" fontWeight={700}>
                        Notifications
                    </Typography>
                    {unreadCount > 0 && (
                        <Tooltip title="Mark all as read">
                            <IconButton size="small" onClick={handleMarkAllRead} color="primary">
                                <DoneAllIcon fontSize="small" />
                            </IconButton>
                        </Tooltip>
                    )}
                </Box>

                {/* Content */}
                <List sx={{ p: 0, maxHeight: 400, overflowY: 'auto' }}>
                    {notifications.length === 0 ? (
                        <Box sx={{ p: 4, textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                            <Box
                                sx={{
                                    width: 60, height: 60,
                                    borderRadius: '50%',
                                    bgcolor: alpha(theme.palette.primary.main, 0.05),
                                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                                    mb: 2, color: 'primary.main'
                                }}
                            >
                                <NotificationsIcon fontSize="large" color="inherit" />
                            </Box>
                            <Typography variant="body1" fontWeight={600} color="text.primary" gutterBottom>
                                All caught up!
                            </Typography>
                            <Typography variant="body2" color="text.secondary">
                                You have no new notifications at the moment.
                            </Typography>
                            <Button
                                size="small"
                                variant="outlined"
                                onClick={fetchNotifications}
                                sx={{ mt: 2 }}
                            >
                                Check again
                            </Button>
                        </Box>
                    ) : (
                        notifications.map((item) => (
                            <ListItemButton
                                key={`${item.type}-${item.id}`}
                                onClick={() => handleItemClick(item.link)}
                                alignItems="flex-start"
                                sx={{
                                    py: 2,
                                    px: 2.5,
                                    borderBottom: `1px solid ${alpha(theme.palette.divider, 0.5)}`,
                                    bgcolor: item.read ? 'transparent' : alpha(theme.palette.primary.main, 0.02),
                                    position: 'relative',
                                    transition: 'all 0.2s',
                                    '&:hover': {
                                        bgcolor: alpha(theme.palette.primary.main, 0.04),
                                    },
                                }}
                            >
                                {/* Unread Indicator Dot */}
                                {!item.read && (
                                    <Box
                                        sx={{
                                            position: 'absolute',
                                            left: 10,
                                            top: 28,
                                            width: 8,
                                            height: 8,
                                            borderRadius: '50%',
                                            bgcolor: 'primary.main',
                                        }}
                                    />
                                )}

                                <ListItemAvatar sx={{ mt: 0.5, minWidth: 48 }}>
                                    <Avatar
                                        sx={{
                                            bgcolor: item.type === 'booking' ? alpha(theme.palette.info.main, 0.1) : alpha(theme.palette.error.main, 0.1),
                                            color: item.type === 'booking' ? 'info.main' : 'error.main',
                                            width: 40,
                                            height: 40,
                                        }}
                                    >
                                        {item.type === 'booking' ? <AssignmentIcon fontSize="small" /> : <GavelIcon fontSize="small" />}
                                    </Avatar>
                                </ListItemAvatar>

                                <ListItemText
                                    primary={
                                        <Box display="flex" justifyContent="space-between" mb={0.5}>
                                            <Typography variant="subtitle2" fontWeight={item.read ? 600 : 700} color="text.primary">
                                                {item.title}
                                            </Typography>
                                            <Typography variant="caption" color="text.secondary" sx={{ opacity: 0.8, display: 'flex', alignItems: 'center', gap: 0.5 }}>
                                                {formatTimeAgo(item.timestamp)}
                                            </Typography>
                                        </Box>
                                    }
                                    secondary={
                                        <Typography variant="body2" color="text.secondary" sx={{ display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden', fontSize: '0.85rem' }}>
                                            {item.subtitle}
                                        </Typography>
                                    }
                                />
                            </ListItemButton>
                        ))
                    )}
                </List>

                {/* Footer */}
                <Box sx={{ p: 1.5, borderTop: `1px solid ${theme.palette.divider}`, textAlign: 'center' }}>
                    <Button
                        fullWidth
                        size="small"
                        onClick={() => {
                            handleClose();
                            router.push('/admin/notifications');
                        }}
                        endIcon={<CircleIcon sx={{ width: 6, height: 6 }} />}
                        sx={{
                            borderRadius: 2,
                            fontWeight: 600,
                            textTransform: 'none',
                            color: 'text.secondary',
                            '&:hover': { color: 'primary.main', bgcolor: alpha(theme.palette.primary.main, 0.04) }
                        }}
                    >
                        View all notifications
                    </Button>
                </Box>
            </Popover>
        </>
    );
};

export default NotificationsMenu;
