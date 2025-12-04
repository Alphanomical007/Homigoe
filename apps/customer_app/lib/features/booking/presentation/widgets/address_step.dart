import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

import '../../models/booking_data.dart';

/// Step 2: Address selection with Google Places integration
class AddressStep extends StatefulWidget {
  final BookingData bookingData;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final Function(BookingData) onUpdate;

  const AddressStep({
    super.key,
    required this.bookingData,
    required this.onNext,
    required this.onPrevious,
    required this.onUpdate,
  });

  @override
  State<AddressStep> createState() => _AddressStepState();
}

class _AddressStepState extends State<AddressStep> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String? _selectedAddress;
  
  // Mock saved addresses for demo
  final List<Map<String, dynamic>> _savedAddresses = [
    {
      'title': 'Home',
      'address': '123, MG Road, Bangalore, Karnataka 560001',
      'type': 'home',
      'icon': Icons.home,
    },
    {
      'title': 'Office',
      'address': '456, Brigade Road, Bangalore, Karnataka 560025',
      'type': 'work',
      'icon': Icons.work,
    },
  ];

  // Mock search results for demo
  final List<String> _searchResults = [
    'HSR Layout, Bangalore, Karnataka',
    'Koramangala, Bangalore, Karnataka',
    'Indiranagar, Bangalore, Karnataka',
    'Whitefield, Bangalore, Karnataka',
    'Electronic City, Bangalore, Karnataka',
  ];

  bool _isSearching = false;
  List<String> _filteredResults = [];

  @override
  void initState() {
    super.initState();
    _selectedAddress = widget.bookingData.selectedAddress;
    if (_selectedAddress != null) {
      _addressController.text = _selectedAddress!;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onAddressSelected(String address) {
    setState(() {
      _selectedAddress = address;
      _addressController.text = address;
      _isSearching = false;
      _searchController.clear();
    });
    _updateBookingData();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isNotEmpty) {
        _filteredResults = _searchResults
            .where((address) => address.toLowerCase().contains(query.toLowerCase()))
            .toList();
      } else {
        _filteredResults.clear();
      }
    });
  }

  void _updateBookingData() {
    final updatedData = widget.bookingData.copyWith(
      selectedAddress: _selectedAddress,
    );
    widget.onUpdate(updatedData);
  }

  bool get _canProceed {
    return _selectedAddress != null && _selectedAddress!.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Text(
            'Service Address',
            style: AppTextStyles.h3.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Where would you like the service?',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Search field
          _buildSearchField(),
          
          const SizedBox(height: 24),
          
          // Content based on search state with constrained height
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6,
            ),
            child: _isSearching ? _buildSearchResults() : _buildSavedAddresses(),
          ),
          
          const SizedBox(height: 24),
          
          // Navigation buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onPrevious,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: _canProceed ? widget.onNext : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build the search field
  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search for area, street name...',
          hintStyle: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.textSecondary,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
              : Icon(
                  Icons.my_location,
                  color: AppColors.primary,
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  /// Build search results list
  Widget _buildSearchResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Results',
          style: AppTextStyles.h5.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _filteredResults.length,
            itemBuilder: (context, index) {
              final address = _filteredResults[index];
              
              return Card(
                elevation: 0,
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: AppColors.border),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    address,
                    style: AppTextStyles.bodyMedium,
                  ),
                  onTap: () => _onAddressSelected(address),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Build saved addresses section
  Widget _buildSavedAddresses() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Current address if selected
        if (_selectedAddress != null) ...[
          Text(
            'Selected Address',
            style: AppTextStyles.h5.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedAddress!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
        ],
        
        // Saved addresses
        Text(
          'Saved Addresses',
          style: AppTextStyles.h5.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              children: [
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _savedAddresses.length,
                  itemBuilder: (context, index) {
                    final addressData = _savedAddresses[index];
                    final isSelected = _selectedAddress == addressData['address'];
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        elevation: 0,
                        color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              addressData['icon'],
                              color: isSelected ? AppColors.textOnPrimary : AppColors.primary,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            addressData['title'],
                            style: AppTextStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            addressData['address'],
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary,
                                )
                              : null,
                          onTap: () => _onAddressSelected(addressData['address']),
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Add new address button
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Add new address feature coming soon!'),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.add_circle_outline,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Add New Address',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}