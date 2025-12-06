import 'package:flutter/material.dart';
import '../../../../shared/theme/design_tokens.dart';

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
  
  // Mock saved addresses for UI preview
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

  // Mock search results for UI preview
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
            style: DesignTokens.headlineMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Where would you like the service?',
            style: DesignTokens.bodyMedium.copyWith(
              color: DesignTokens.textMuted,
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
                    foregroundColor: DesignTokens.textHigh,
                    side: BorderSide(color: DesignTokens.borderSubtle),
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
                    backgroundColor: DesignTokens.primary,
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
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DesignTokens.borderSubtle),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search for area, street name...',
          hintStyle: DesignTokens.bodyMedium.copyWith(
            color: DesignTokens.textMuted,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: DesignTokens.textMuted,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: DesignTokens.textMuted,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
              : Icon(
                  Icons.my_location,
                  color: DesignTokens.primary,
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
          style: DesignTokens.headlineSmall.copyWith(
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
                color: DesignTokens.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: DesignTokens.borderSubtle),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.location_on,
                    color: DesignTokens.primary,
                  ),
                  title: Text(
                    address,
                    style: DesignTokens.bodyMedium,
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
            style: DesignTokens.headlineSmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DesignTokens.primary),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: DesignTokens.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _selectedAddress!,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textHigh,
                    ),
                  ),
                ),
                Icon(
                  Icons.check_circle,
                  color: DesignTokens.primary,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
        ],
        
        // Saved addresses
        Text(
          'Saved Addresses',
          style: DesignTokens.headlineSmall.copyWith(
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
                        color: isSelected ? DesignTokens.primary.withValues(alpha: 0.1) : DesignTokens.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? DesignTokens.primary : DesignTokens.borderSubtle,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: isSelected
                                ? DesignTokens.primary
                                : DesignTokens.textHigh.withValues(alpha: 0.08),
                            child: Icon(
                              addressData['icon'] as IconData,
                              color:
                                  isSelected ? Colors.white : DesignTokens.textHigh,
                            ),
                          ),
                          title: Text(
                            addressData['title'],
                            style: DesignTokens.titleSmall.copyWith(
                              color: DesignTokens.textHigh,
                            ),
                          ),
                          subtitle: Text(
                            addressData['address'],
                            style: DesignTokens.bodySmall.copyWith(
                              color: DesignTokens.textMuted,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: DesignTokens.primary,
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
                        content: Text('Manage addresses from your profile for now.'),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: DesignTokens.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: DesignTokens.borderSubtle, style: BorderStyle.solid),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.add_circle_outline,
                          color: DesignTokens.primary,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Add New Address',
                          style: DesignTokens.bodyMedium.copyWith(
                            color: DesignTokens.primary,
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