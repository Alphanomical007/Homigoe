import React, { useState } from 'react';
import {
    Avatar,
    Menu,
    MenuItem,
    ListItemIcon,
    ListItemText,
    Divider,
    Typography,
    Box
} from '@mui/material';
import {
    Person as PersonIcon,
    Settings as SettingsIcon,
    Logout as LogoutIcon,
} from '@mui/icons-material';
import { useAuth } from '@/contexts/AuthContext';
import { useRouter } from 'next/navigation';
import { doc, getDoc, onSnapshot } from 'firebase/firestore';
import { db, auth } from '@/lib/firebase';
import { useEffect } from 'react';

const ProfileMenu: React.FC = () => {
    const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
    const { user, isAdmin } = useAuth();
    const router = useRouter();
    const open = Boolean(anchorEl);
    const [profileImage, setProfileImage] = useState<string | null>(null);

    useEffect(() => {
        // Use onSnapshot for real-time updates
        const docRef = doc(db, 'adminProfiles', 'default');
        const unsubscribe = onSnapshot(docRef, (docSnap) => {
            if (docSnap.exists()) {
                const data = docSnap.data();
                setProfileImage(data.photoUrl);
                // We could also update display name here if we had a local state for it, 
                // but currently it relies on Auth Context 'user'.
                // If you want to show the DB name instead of Auth name:
                // setDisplayName(data.displayName); 
            }
        }, (error) => {
            console.error("Error listening to admin profile:", error);
        });

        return () => unsubscribe();
    }, []);

    const handleClick = (event: React.MouseEvent<HTMLElement>) => {
        setAnchorEl(event.currentTarget);
    };

    const handleClose = () => {
        setAnchorEl(null);
    };

    const handleLogout = async () => {
        try {
            if (auth) {
                await auth.signOut();
            } else {
                console.warn("Auth instance not found, forcing local redirect");
            }
            // Force hard reload to clear any lingering client state
            window.location.href = '/login';
            handleClose();
        } catch (error) {
            console.error("Error signing out:", error);
            alert("Logout failed. Forcing redirect...");
            window.location.href = '/login';
        }
    };

    return (
        <>
            <Avatar
                onClick={handleClick}
                sx={{
                    width: 36,
                    height: 36,
                    bgcolor: 'primary.main',
                    cursor: 'pointer',
                    transition: 'transform 0.2s',
                    '&:hover': {
                        transform: 'scale(1.1)',
                    }
                }}
                src={profileImage || user?.photoURL || undefined}
            >
                {user?.displayName?.charAt(0) || 'A'}
            </Avatar>
            <Menu
                anchorEl={anchorEl}
                open={open}
                onClose={handleClose}
                onClick={handleClose}
                transformOrigin={{ horizontal: 'right', vertical: 'top' }}
                anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
                PaperProps={{
                    elevation: 0,
                    sx: {
                        width: 220,
                        overflow: 'visible',
                        filter: 'drop-shadow(0px 2px 8px rgba(0,0,0,0.32))',
                        mt: 1.5,
                        '& .MuiAvatar-root': {
                            width: 32,
                            height: 32,
                            ml: -0.5,
                            mr: 1,
                        },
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
                <Box sx={{ px: 2, py: 1.5 }}>
                    <Typography variant="subtitle2" noWrap sx={{ fontWeight: 600 }}>
                        {user?.displayName || 'Admin'}
                    </Typography>
                    <Typography variant="caption" color="text.secondary" noWrap display="block">
                        {user?.email}
                    </Typography>
                    {isAdmin && (
                        <Typography variant="caption" color="primary" sx={{ mt: 0.5, display: 'inline-block', px: 0.8, py: 0.2, bgcolor: 'primary.light', color: 'primary.contrastText', borderRadius: 1, fontSize: '0.65rem' }}>
                            ADMINISTRATOR
                        </Typography>
                    )}
                </Box>
                <Divider />
                <MenuItem onClick={() => {
                    router.push('/profile');
                    handleClose();
                }}>
                    <ListItemIcon>
                        <PersonIcon fontSize="small" />
                    </ListItemIcon>
                    <ListItemText primary="Profile" />
                </MenuItem>
                <MenuItem onClick={() => {
                    router.push('/settings');
                    handleClose();
                }}>
                    <ListItemIcon>
                        <SettingsIcon fontSize="small" />
                    </ListItemIcon>
                    <ListItemText primary="Settings" />
                </MenuItem>
                <Divider />
                <MenuItem onClick={handleLogout} sx={{ color: 'error.main' }}>
                    <ListItemIcon>
                        <LogoutIcon fontSize="small" color="error" />
                    </ListItemIcon>
                    <ListItemText primary="Logout" />
                </MenuItem>
            </Menu>
        </>
    );
};

export default ProfileMenu;
