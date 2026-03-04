import React, { useEffect, useState } from 'react';
import {
    Drawer,
    Box,
    Typography,
    IconButton,
    Avatar,
    Chip,
    Button,
    Divider,
    Stack,
    Alert,
    Tabs,
    Tab,
    Card,
    CardContent,
    useTheme,
    Grid,
    ChipProps,
    Tooltip,
    Dialog,
    DialogTitle,
    DialogContent,
    DialogContentText,
    DialogActions,
} from '@mui/material';
import CloseIcon from '@mui/icons-material/Close';
import { Provider } from '@/services/userService';
import { format } from 'date-fns';
import CheckCircleIcon from '@mui/icons-material/CheckCircle';
import CancelIcon from '@mui/icons-material/Cancel';
import BlockIcon from '@mui/icons-material/Block';
import VerifiedIcon from '@mui/icons-material/Verified';
import BusinessIcon from '@mui/icons-material/Business';
import LocationOnIcon from '@mui/icons-material/LocationOn';
import EmailIcon from '@mui/icons-material/Email';
import PhoneIcon from '@mui/icons-material/Phone';
import CalendarMonthIcon from '@mui/icons-material/CalendarMonth';
import ArticleIcon from '@mui/icons-material/Article';
import AccountBalanceIcon from '@mui/icons-material/AccountBalance';
import BadgeIcon from '@mui/icons-material/Badge';
import DownloadIcon from '@mui/icons-material/Download';
import VisibilityIcon from '@mui/icons-material/Visibility';
import InfoIcon from '@mui/icons-material/Info';
import ContentCopyIcon from '@mui/icons-material/ContentCopy';
import Image from 'next/image';

interface ProviderDetailDrawerProps {
    open: boolean;
    onClose: () => void;
    provider: Provider | null;
    onAction: (type: 'approve' | 'reject' | 'suspend' | 'activate') => void;
}

interface TabPanelProps {
    children?: React.ReactNode;
    index: number;
    value: number;
}

function TabPanel(props: TabPanelProps) {
    const { children, value, index, ...other } = props;
    return (
        <div
            role="tabpanel"
            hidden={value !== index}
            id={`simple-tabpanel-${index}`}
            aria-labelledby={`simple-tab-${index}`}
            {...other}
            style={{ height: '100%', overflowY: 'auto' }}
        >
            {value === index && (
                <Box sx={{ p: 3 }}>
                    {children}
                </Box>
            )}
        </div>
    );
}

export default function ProviderDetailDrawer({ open, onClose, provider, onAction }: ProviderDetailDrawerProps) {
    const theme = useTheme();
    const [tabValue, setTabValue] = useState(0);
    const [pendingAction, setPendingAction] = useState<'approve' | 'reject' | 'suspend' | 'activate' | null>(null);

    useEffect(() => {
        if (open) {
            setTabValue(0);
        }
    }, [open]);

    if (!provider) return null;

    const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
        setTabValue(newValue);
    };

    const getStatusColor = (status: string): ChipProps['color'] => {
        switch (status) {
            case 'Active': return 'success';
            case 'Pending Approval': return 'warning';
            case 'Suspended': return 'error';
            case 'Rejected': return 'error';
            default: return 'default';
        }
    };

    // Helper to render detail row
    const DetailRow = ({ icon: Icon, label, value }: { icon: React.ElementType; label: string; value?: string | number }) => (
        <Stack direction="row" spacing={2} alignItems="flex-start" sx={{ mb: 2 }}>
            <Avatar sx={{ bgcolor: 'action.selected', color: 'primary.main', width: 32, height: 32 }}>
                <Icon sx={{ fontSize: 18 }} />
            </Avatar>
            <Box>
                <Typography variant="caption" color="text.secondary" display="block">
                    {label}
                </Typography>
                <Typography variant="body2" color="text.primary">
                    {value || 'Not provided'}
                </Typography>
            </Box>
        </Stack>
    );

    return (
        <Drawer
            anchor="right"
            open={open}
            onClose={onClose}
            PaperProps={{
                sx: { width: { xs: '100%', sm: 500, md: 600 } }
            }}
        >
            {/* Header */}
            <Box sx={{
                p: 3,
                background: provider.status === 'Pending Approval'
                    ? `linear-gradient(135deg, ${theme.palette.warning.light} 0%, ${theme.palette.background.paper} 100%)`
                    : `linear-gradient(135deg, ${theme.palette.primary.light} 0%, ${theme.palette.background.paper} 100%)`,
                color: theme.palette.text.primary,
                position: 'relative'
            }}>
                <IconButton
                    onClick={onClose}
                    sx={{ position: 'absolute', right: 8, top: 8 }}
                >
                    <CloseIcon />
                </IconButton>

                <Stack direction="row" spacing={2} alignItems="center">
                    <Avatar
                        src={provider.photoURL}
                        alt={provider.name}
                        sx={{ width: 80, height: 80, border: '3px solid white', boxShadow: 2 }}
                    >
                        {provider.name.charAt(0)}
                    </Avatar>
                    <Box>
                        <Stack direction="row" spacing={1} alignItems="center" sx={{ mb: 0.5 }}>
                            <Typography variant="h5" fontWeight="bold">
                                {provider.name}
                            </Typography>
                            {provider.isVerified && (
                                <VerifiedIcon color="primary" sx={{ fontSize: 20 }} />
                            )}
                        </Stack>
                        <Chip
                            label={provider.status}
                            color={getStatusColor(provider.status)}
                            size="small"
                        />
                        <Stack direction="row" spacing={1} sx={{ mt: 1.5 }}>
                            <Button
                                size="small"
                                variant="outlined"
                                startIcon={<EmailIcon />}
                                onClick={() => {
                                    if (provider.email) {
                                        window.open(`mailto:${provider.email}`, '_blank');
                                    }
                                }}
                                disabled={!provider.email}
                            >
                                Email
                            </Button>
                            <Button
                                size="small"
                                variant="outlined"
                                startIcon={<PhoneIcon />}
                                onClick={() => {
                                    if (provider.phone) {
                                        window.open(`tel:${provider.phone}`, '_self');
                                    }
                                }}
                                disabled={!provider.phone}
                            >
                                Call
                            </Button>
                            <Tooltip title="Copy email">
                                <span>
                                    <IconButton
                                        size="small"
                                        onClick={() => {
                                            if (provider.email && navigator.clipboard?.writeText) {
                                                navigator.clipboard.writeText(provider.email);
                                            }
                                        }}
                                        disabled={!provider.email}
                                    >
                                        <EmailIcon fontSize="small" />
                                    </IconButton>
                                </span>
                            </Tooltip>
                            <Tooltip title="Copy phone">
                                <span>
                                    <IconButton
                                        size="small"
                                        onClick={() => {
                                            if (provider.phone && navigator.clipboard?.writeText) {
                                                navigator.clipboard.writeText(provider.phone);
                                            }
                                        }}
                                        disabled={!provider.phone}
                                    >
                                        <PhoneIcon fontSize="small" />
                                    </IconButton>
                                </span>
                            </Tooltip>
                            <Tooltip title="Copy Provider ID">
                                <span>
                                    <IconButton
                                        size="small"
                                        onClick={() => {
                                            if (navigator.clipboard?.writeText) {
                                                navigator.clipboard.writeText(provider.id);
                                            }
                                        }}
                                    >
                                        <ContentCopyIcon fontSize="small" />
                                    </IconButton>
                                </span>
                            </Tooltip>
                        </Stack>
                    </Box>
                </Stack>
            </Box>

            {/* Alert for Pending */}
            {provider.status === 'Pending Approval' && (
                <Alert severity="warning" sx={{ borderRadius: 0 }}>
                    This provider is waiting for approval. Please review their details and documents below.
                </Alert>
            )}

            {/* Tabs */}
            <Box sx={{ borderBottom: 1, borderColor: 'divider' }}>
                <Tabs value={tabValue} onChange={handleTabChange} aria-label="provider details tabs">
                    <Tab label="Overview" />
                    <Tab label="Business & Verification" />
                    <Tab label="Documents" />
                </Tabs>
            </Box>

            {/* Content Container - Scrollable */}
            <Box sx={{ flexGrow: 1, overflowY: 'auto', pb: 10 }}> {/* pb-10 for sticky footer space */}

                {/* Tab 1: Overview */}
                <TabPanel value={tabValue} index={0}>
                    <Grid container spacing={2} sx={{ mb: 3 }}>
                        <Grid size={{ xs: 6 }}>
                            <Card variant="outlined">
                                <CardContent sx={{ p: 2, '&:last-child': { p: 2 } }}>
                                    <Typography variant="caption" color="text.secondary">Rating</Typography>
                                    <Stack direction="row" alignItems="center" spacing={0.5}>
                                        <Typography variant="h6">{provider.averageRating.toFixed(1)}</Typography>
                                        <Typography variant="caption">/ 5.0</Typography>
                                    </Stack>
                                </CardContent>
                            </Card>
                        </Grid>
                        <Grid size={{ xs: 6 }}>
                            <Card variant="outlined">
                                <CardContent sx={{ p: 2, '&:last-child': { p: 2 } }}>
                                    <Typography variant="caption" color="text.secondary">Reviews</Typography>
                                    <Typography variant="h6">{provider.reviewCount || 0}</Typography>
                                </CardContent>
                            </Card>
                        </Grid>
                    </Grid>

                    <Box sx={{ mb: 4 }}>
                        <Typography variant="subtitle2" sx={{ mb: 2, textTransform: 'uppercase', color: 'text.secondary', fontWeight: 'bold' }}>
                            Contact Info
                        </Typography>
                        <DetailRow icon={EmailIcon} label="Email Address" value={provider.email} />
                        <DetailRow icon={PhoneIcon} label="Phone Number" value={provider.phone} />
                        <DetailRow icon={LocationOnIcon} label="City" value={provider.city} />
                        <DetailRow icon={CalendarMonthIcon} label="Joined On" value={format(new Date(provider.joinDate), 'PPP')} />
                    </Box>

                    <Box>
                        <Typography variant="subtitle2" sx={{ mb: 1, textTransform: 'uppercase', color: 'text.secondary', fontWeight: 'bold' }}>
                            About
                        </Typography>
                        <Typography variant="body2" color="text.secondary" sx={{ lineHeight: 1.6 }}>
                            {provider.description || provider.bio || "No description provided."}
                        </Typography>
                    </Box>
                </TabPanel>

                {/* Tab 2: Business & Verification */}
                <TabPanel value={tabValue} index={1}>
                    {/* Business Details */}
                    <Box sx={{ mb: 4 }}>
                        <Typography variant="h6" sx={{ mb: 2, display: 'flex', alignItems: 'center', gap: 1 }}>
                            <BusinessIcon color="action" /> Business Details
                        </Typography>
                        <Card variant="outlined">
                            <CardContent>
                                <DetailRow icon={BusinessIcon} label="Business Name" value={provider.businessName} />
                                <DetailRow icon={ArticleIcon} label="Service Category" value={provider.serviceCategory} />
                                <DetailRow icon={InfoIcon} label="Sub Categories" value={provider.categories?.join(', ')} />
                                <DetailRow icon={BadgeIcon} label="Experience" value={`${provider.experienceYears || 0} Years`} />
                            </CardContent>
                        </Card>
                    </Box>

                    {/* Address Details */}
                    <Box sx={{ mb: 4 }}>
                        <Typography variant="h6" sx={{ mb: 2, display: 'flex', alignItems: 'center', gap: 1 }}>
                            <LocationOnIcon color="action" /> Address Details
                        </Typography>
                        <Card variant="outlined">
                            <CardContent>
                                {provider.address ? (
                                    <>
                                        <Typography variant="body2">{provider.address.street}</Typography>
                                        <Typography variant="body2">{provider.address.city}, {provider.address.state} {provider.address.zip}</Typography>
                                        <Typography variant="body2">{provider.address.country}</Typography>
                                    </>
                                ) : (
                                    <Typography variant="body2" color="text.secondary">No address details provided.</Typography>
                                )}
                            </CardContent>
                        </Card>
                    </Box>

                    {/* Bank Details */}
                    <Box sx={{ mb: 4 }}>
                        <Typography variant="h6" sx={{ mb: 2, display: 'flex', alignItems: 'center', gap: 1 }}>
                            <AccountBalanceIcon color="action" /> Bank Details
                        </Typography>
                        <Card variant="outlined">
                            <CardContent>
                                {provider.bankDetails ? (
                                    <>
                                        <DetailRow icon={AccountBalanceIcon} label="Bank Name" value={provider.bankDetails.bankName} />
                                        <DetailRow icon={BadgeIcon} label="Account Holder" value={provider.bankDetails.accountHolderName} />
                                        <DetailRow icon={InfoIcon} label="Account Number" value={provider.bankDetails.accountNumber} />
                                        <DetailRow icon={InfoIcon} label="IFSC Code" value={provider.bankDetails.ifscCode} />
                                    </>
                                ) : (
                                    <Typography variant="body2" color="text.secondary">No bank details provided.</Typography>
                                )}
                            </CardContent>
                        </Card>
                    </Box>

                    {/* Identity Details */}
                    <Box sx={{ mb: 4 }}>
                        <Typography variant="h6" sx={{ mb: 2, display: 'flex', alignItems: 'center', gap: 1 }}>
                            <BadgeIcon color="action" /> Identity Proofs
                        </Typography>
                        <Card variant="outlined">
                            <CardContent>
                                {provider.identity ? (
                                    <>
                                        <DetailRow icon={BadgeIcon} label="PAN Number" value={provider.identity.panNumber} />
                                        <DetailRow icon={BadgeIcon} label="Aadhaar Number" value={provider.identity.aadhaarNumber} />
                                    </>
                                ) : (
                                    <Typography variant="body2" color="text.secondary">No identity numbers provided.</Typography>
                                )}
                            </CardContent>
                        </Card>
                    </Box>
                </TabPanel>

                {/* Tab 3: Documents */}
                <TabPanel value={tabValue} index={2}>
                    {provider.documents && Object.keys(provider.documents).isNotEmpty && (
                        <Box sx={{ mb: 2, display: 'flex', justifyContent: 'flex-end' }}>
                            <Button
                                size="small"
                                variant="outlined"
                                startIcon={<ContentCopyIcon />}
                                onClick={() => {
                                    const links = Object.entries(provider.documents ?? {})
                                        .filter(([key, value]) => key !== 'other' && !!value && !Array.isArray(value))
                                        .map(([key, value]) => `${key}: ${String(value)}`)
                                        .join('\n');
                                    if (links && navigator.clipboard?.writeText) {
                                        navigator.clipboard.writeText(links);
                                    }
                                }}
                            >
                                Copy All Links
                            </Button>
                        </Box>
                    )}
                    <Grid container spacing={2}>
                        {provider.documents && Object.entries(provider.documents).map(([key, url]) => {
                            if (!url || key === 'other') return null;
                            if (Array.isArray(url)) return null;

                            const docLabel = key.replace(/([A-Z])/g, ' $1').trim().toUpperCase();

                            return (
                                <Grid size={{ xs: 12, sm: 6 }} key={key}>
                                    <Card variant="outlined" sx={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
                                        <Box sx={{ p: 2, bgcolor: 'action.hover', display: 'flex', justifyContent: 'center', alignItems: 'center', height: 140, position: 'relative' }}>
                                            {(url as string).toLowerCase().match(/\.(jpeg|jpg|png)$/) ? (
                                                <Image
                                                    src={url as string}
                                                    alt={docLabel}
                                                    fill
                                                    sizes="(max-width: 600px) 100vw, 280px"
                                                    style={{ objectFit: 'contain' }}
                                                />
                                            ) : (
                                                <ArticleIcon sx={{ fontSize: 60, color: 'text.secondary' }} />
                                            )}
                                        </Box>
                                        <CardContent sx={{ flexGrow: 1 }}>
                                            <Typography variant="subtitle2" fontWeight="bold">
                                                {docLabel}
                                            </Typography>
                                            <Typography variant="caption" color="text.secondary">
                                                Uploaded on {format(new Date(provider.joinDate), 'PP')}
                                            </Typography>
                                        </CardContent>
                                        <Divider />
                                        <Stack direction="row" spacing={0} divider={<Divider orientation="vertical" flexItem />}>
                                            <Button
                                                fullWidth
                                                startIcon={<VisibilityIcon />}
                                                onClick={() => window.open(url as string, '_blank')}
                                            >
                                                View
                                            </Button>
                                            <Button
                                                fullWidth
                                                startIcon={<DownloadIcon />}
                                                onClick={() => {
                                                    const link = document.createElement('a');
                                                    link.href = url as string;
                                                    link.download = `${key}_${provider.name}`;
                                                    link.click();
                                                }}
                                            >
                                                Download
                                            </Button>
                                        </Stack>
                                        <Divider />
                                        <Button
                                            fullWidth
                                            startIcon={<ContentCopyIcon />}
                                            onClick={() => {
                                                if (navigator.clipboard?.writeText) {
                                                    navigator.clipboard.writeText(url as string);
                                                }
                                            }}
                                        >
                                            Copy Link
                                        </Button>
                                    </Card>
                                </Grid>
                            );
                        })}
                        {(!provider.documents || Object.keys(provider.documents).length === 0) && (
                            <Box sx={{ p: 4, width: '100%', textAlign: 'center' }}>
                                <Typography color="text.secondary">No documents uploaded.</Typography>
                            </Box>
                        )}
                    </Grid>
                </TabPanel>
            </Box>

            {/* Sticky Actions Footer */}
            <Box sx={{
                p: 2,
                borderTop: 1,
                borderColor: 'divider',
                bgcolor: 'background.paper',
                boxShadow: '0px -2px 10px rgba(0,0,0,0.05)',
                zIndex: 10
            }}>
                <Stack direction="row" spacing={2} justifyContent="flex-end">
                    {provider.status === 'Pending Approval' ? (
                        <>
                            <Button
                                variant="outlined"
                                color="error"
                                startIcon={<CancelIcon />}
                                onClick={() => setPendingAction('reject')}
                                sx={{ py: 1.5, minWidth: 120 }}
                            >
                                Reject
                            </Button>
                            <Button
                                variant="contained"
                                color="success"
                                startIcon={<CheckCircleIcon />}
                                onClick={() => setPendingAction('approve')}
                                sx={{ py: 1.5, minWidth: 120 }}
                            >
                                Approve
                            </Button>
                        </>
                    ) : provider.status === 'Active' ? (
                        <Button
                            variant="outlined"
                            color="warning"
                            startIcon={<BlockIcon />}
                            onClick={() => setPendingAction('suspend')}
                            sx={{ py: 1.5 }}
                        >
                            Suspend Provider
                        </Button>
                    ) : (
                        <Button
                            variant="contained"
                            color="success"
                            startIcon={<CheckCircleIcon />}
                            onClick={() => setPendingAction('activate')}
                            sx={{ py: 1.5 }}
                        >
                            Re-Activate
                        </Button>
                    )}
                </Stack>
            </Box>
            <Dialog open={pendingAction !== null} onClose={() => setPendingAction(null)} maxWidth="xs" fullWidth>
                <DialogTitle>
                    {pendingAction === 'approve'
                        ? 'Approve provider?'
                        : pendingAction === 'reject'
                          ? 'Reject provider?'
                          : pendingAction === 'suspend'
                            ? 'Suspend provider?'
                            : 'Re-activate provider?'}
                </DialogTitle>
                <DialogContent>
                    <DialogContentText>
                        {pendingAction === 'approve' && `Confirm approving ${provider.name}. They will be marked active immediately.`}
                        {pendingAction === 'reject' && `Confirm rejecting ${provider.name}. This can be reversed later from provider actions.`}
                        {pendingAction === 'suspend' && `Confirm suspending ${provider.name}. They will stop receiving new jobs.`}
                        {pendingAction === 'activate' && `Confirm re-activating ${provider.name}. They will become available again.`}
                    </DialogContentText>
                </DialogContent>
                <DialogActions>
                    <Button onClick={() => setPendingAction(null)}>Cancel</Button>
                    <Button
                        variant="contained"
                        color={pendingAction === 'approve' || pendingAction === 'activate' ? 'success' : 'error'}
                        onClick={() => {
                            if (!pendingAction) return;
                            onAction(pendingAction);
                            setPendingAction(null);
                        }}
                    >
                        Confirm
                    </Button>
                </DialogActions>
            </Dialog>
        </Drawer>
    );
}
