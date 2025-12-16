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
} from '@mui/material';
import {
    Notifications as NotificationsIcon,
    Assignment as AssignmentIcon,
    Gavel as GavelIcon,
    CheckCircle as CheckCircleIcon,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import { BookingService, DisputeService, Booking, Dispute } from '@/services/userService';

const NotificationsMenu: React.FC = () => {
    const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
    const [notifications, setNotifications] = useState<any[]>([]);
    const [loading, setLoading] = useState(false);
    const router = useRouter();

    const open = Boolean(anchorEl);

    const fetchNotifications = async () => {
        setLoading(true);
        try {
            // Fetch recent pending bookings
            const { data: bookings } = await BookingService.getBookings({
                page: 0,
                pageSize: 5,
                status: 'Pending',
                // Removing sort to avoid missing index error temporarily
                // sortField: 'createdAt',
                // sortOrder: 'desc',
            });

            // Fetch recent active disputes
            const { data: disputes } = await DisputeService.getDisputes({
                page: 0,
                pageSize: 5,
                status: 'Pending',
                // Removing sort to avoid missing index error temporarily
                // sortField: 'createdAt',
                // sortOrder: 'desc',
            });

            const combined = [
                ...bookings.map((b: Booking) => ({
                    id: b.id,
                    type: 'booking',
                    title: `New Booking: ${b.service}`,
                    subtitle: `${b.customerName} - ${new Date(b.createdAt).toLocaleDateString()}`,
                    timestamp: new Date(b.createdAt),
                    link: '/bookings?status=Pending',
                })),
                ...disputes.map((d: Dispute) => ({
                    id: d.id,
                    type: 'dispute',
                    title: `Dispute: ${d.issueType}`,
                    subtitle: `Booking ${d.bookingId} - ${d.status}`,
                    timestamp: new Date(d.createdAt),
                    link: '/disputes?status=Pending',
                })),
            ].sort((a, b) => b.timestamp.getTime() - a.timestamp.getTime()).slice(0, 10);

            setNotifications(combined);
        } catch (error) {
            console.error('Failed to load notifications', error);
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        fetchNotifications();
        const interval = setInterval(fetchNotifications, 60000); // Refresh every minute
        return () => clearInterval(interval);
    }, []);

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

    return (
        <>
            <Tooltip title="Notifications">
                <IconButton
                    color="inherit"
                    onClick={handleClick}
                    sx={{ mr: 2, color: 'inherit' }}
                >
                    <Badge badgeContent={notifications.length} color="error" invisible={notifications.length === 0}>
                        <NotificationsIcon />
                    </Badge>
                </IconButton>
            </Tooltip>
            <Menu
                anchorEl={anchorEl}
                open={open}
                onClose={handleClose}
                transformOrigin={{ horizontal: 'right', vertical: 'top' }}
                anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
                PaperProps={{
                    sx: {
                        width: 360,
                        maxHeight: 480,
                        mt: 1.5,
                        overflow: 'visible',
                        filter: 'drop-shadow(0px 2px 8px rgba(0,0,0,0.32))',
                        '&:before': {
                            content: '""',
                            display: 'block',
                            position: 'absolute',
                            top: 0,
                            right: 14,
                            width: 10,
                            height: 10,
                            bgcolor: 'background.paper',
                            transform: 'translateY(-50%) rotate(45deg)',
                            zIndex: 0,
                        },
                    },
                }}
            >
                <Box sx={{ p: 2, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                    <Typography variant="h6" fontSize="1rem" fontWeight={700}>
                        Notifications
                    </Typography>
                    <Button size="small" onClick={fetchNotifications} disabled={loading}>
                        Refresh
                    </Button>
                </Box>
                <Divider />
                {notifications.length === 0 ? (
                    <Box sx={{ p: 3, textAlign: 'center' }}>
                        <Typography variant="body2" color="text.secondary">
                            No new notifications
                        </Typography>
                    </Box>
                ) : (
                    notifications.map((notification) => (
                        <MenuItem key={`${notification.type}-${notification.id}`} onClick={() => handleItemClick(notification.link)} sx={{ py: 1.5 }}>
                            <ListItemIcon>
                                {notification.type === 'booking' ? (
                                    <AssignmentIcon color="primary" fontSize="small" />
                                ) : (
                                    <GavelIcon color="error" fontSize="small" />
                                )}
                            </ListItemIcon>
                            <ListItemText
                                primary={notification.title}
                                secondary={notification.subtitle}
                                primaryTypographyProps={{ variant: 'subtitle2', fontWeight: 600 }}
                                secondaryTypographyProps={{ variant: 'caption', noWrap: true }}
                            />
                            <Box sx={{ ml: 1, display: 'flex', alignItems: 'center' }}>
                                {/* <Typography variant="caption" color="text.secondary">
                  {timeAgo(notification.timestamp)}
                </Typography> */}
                            </Box>
                        </MenuItem>
                    ))
                )}
                <Divider />
                <Box sx={{ p: 1, textAlign: 'center' }}>
                    <Button size="small" onClick={() => router.push('/admin/notifications')}>
                        View All
                    </Button>
                </Box>
            </Menu>
        </>
    );
};

export default NotificationsMenu;
