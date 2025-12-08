import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../services/supabase_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _supabase = SupabaseService();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;


  @override
  void initState() {
    super.initState();
    _loadUsers();
    _subscribeToUserUpdates();
  }

  Future<void> _loadUsers() async {
    try {
      setState(() => _isLoading = true);
      final response = await _supabase.client
          .from('users')
          .select('''
            *,
            deposit_history (
              amount,
              status,
              created_at
            )
          ''')
          .eq('is_admin', false)
          .order('created_at', ascending: false);

      setState(() {
        _users = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading users: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  void _subscribeToUserUpdates() {
    _supabase.client
        .from('users')
        .stream(primaryKey: ['id'])
        .eq('is_admin', false)
        .listen((List<Map<String, dynamic>> data) {
          if (mounted) {
            setState(() => _users = data);
          }
        });
  }

  Future<void> _updateUserStatus(String userId, String status) async {
    try {
      await _supabase.client
          .from('users')
          .update({'status': status})
          .eq('id', userId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User status updated successfully')),
      );
      _loadUsers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating user status: $e')),
      );
    }
  }

  void _applyFilters() {
    List<UserModel> result = List.from(_users);
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((user) => 
        user.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        user.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        user.phone.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    // Apply role filter
    if (_filterRole != 'All') {
      result = result.where((user) => user.role == _filterRole.toLowerCase()).toList();
    }
    
    // Apply sorting
    result.sort((a, b) {
      int compareResult;
      switch (_sortBy) {
        case 'name':
          compareResult = a.fullName.compareTo(b.fullName);
          break;
        case 'email':
          compareResult = a.email.compareTo(b.email);
          break;
        case 'role':
          compareResult = a.role.compareTo(b.role);
          break;
        case 'created':
          compareResult = a.createdAt.compareTo(b.createdAt);
          break;
        default:
          compareResult = a.fullName.compareTo(b.fullName);
      }
      
      return _ascending ? compareResult : -compareResult;
    });
    
    setState(() {
      _filteredUsers = result;
    });
  }

  void _showUserDetails(UserModel user) {
    setState(() {
      _selectedUser = user;
      _isEditing = false;
      _nameController.text = user.fullName;
      _emailController.text = user.email;
      _phoneController.text = user.phone;
      _selectedRole = user.role;
    });
    
    _showUserBottomSheet();
  }

  void _editUser() {
    setState(() {
      _isEditing = true;
    });
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    final updatedUser = UserModel(
      id: _selectedUser!.id,
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _selectedRole,
      createdAt: _selectedUser!.createdAt,
    );
    
    try {
      await _supabaseService.updateUser(updatedUser);
      
      if (mounted) {
        Navigator.pop(context); // Close bottom sheet
        
        // Update local list
        final updatedIndex = _users.indexWhere((user) => user.id == updatedUser.id);
        if (updatedIndex != -1) {
          setState(() {
            _users[updatedIndex] = updatedUser;
            _applyFilters();
          });
        }
        
        _showSuccessSnackBar('User updated successfully');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to update user: ${e.toString()}');
      }
    }
  }

  Future<void> _deleteUser() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text(
          'Are you sure you want to delete this user? This action cannot be undone.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    
    if (confirmed != true) {
      return;
    }
    
    try {
      await _supabaseService.deleteUser(_selectedUser!.id);
      
      if (mounted) {
        Navigator.pop(context); // Close bottom sheet
        
        // Update local list
        setState(() {
          _users.removeWhere((user) => user.id == _selectedUser!.id);
          _applyFilters();
        });
        
        _showSuccessSnackBar('User deleted successfully');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to delete user: ${e.toString()}');
      }
    }
  }

  void _showUserBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isEditing ? 'Edit User' : 'User Details',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_isEditing) ...[
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Full Name'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        readOnly: true, // Email cannot be changed
                        enabled: false,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(labelText: 'Phone Number'),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedRole,
                        decoration: const InputDecoration(labelText: 'Role'),
                        items: const [
                          DropdownMenuItem(value: 'user', child: Text('User')),
                          DropdownMenuItem(value: 'admin', child: Text('Admin')),
                        ],
                        onChanged: (value) {
                          setModalState(() {
                            _selectedRole = value!;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a role';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setModalState(() {
                                _isEditing = false;
                                _nameController.text = _selectedUser!.fullName;
                                _phoneController.text = _selectedUser!.phone;
                                _selectedRole = _selectedUser!.role;
                              }),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _saveUser,
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      ListTile(
                        title: const Text('Full Name'),
                        subtitle: Text(_selectedUser!.fullName),
                      ),
                      ListTile(
                        title: const Text('Email'),
                        subtitle: Text(_selectedUser!.email),
                      ),
                      ListTile(
                        title: const Text('Phone'),
                        subtitle: Text(_selectedUser!.phone),
                      ),
                      ListTile(
                        title: const Text('Role'),
                        subtitle: Text(
                          _selectedUser!.role.substring(0, 1).toUpperCase() + 
                          _selectedUser!.role.substring(1)
                        ),
                      ),
                      ListTile(
                        title: const Text('Registered Date'),
                        subtitle: Text(_formatDate(_selectedUser!.createdAt)),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => setModalState(() {
                                _editUser();
                              }),
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _deleteUser,
                              icon: const Icon(Icons.delete, color: Colors.red),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              label: const Text('Delete'),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filters bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search by name, email or phone',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _applyFilters();
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Role filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Filter by Role',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        value: _filterRole,
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All Roles')),
                          DropdownMenuItem(value: 'User', child: Text('User')),
                          DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                        ],
                        onChanged: (String? value) {
                          setState(() {
                            _filterRole = value!;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Sort by
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Sort by',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        value: _sortBy,
                        items: const [
                          DropdownMenuItem(value: 'name', child: Text('Name')),
                          DropdownMenuItem(value: 'email', child: Text('Email')),
                          DropdownMenuItem(value: 'role', child: Text('Role')),
                          DropdownMenuItem(value: 'created', child: Text('Registration Date')),
                        ],
                        onChanged: (String? value) {
                          setState(() {
                            _sortBy = value!;
                            _applyFilters();
                          });
                        },
                      ),
                    ),
                    IconButton(
                      icon: Icon(_ascending ? Icons.arrow_upward : Icons.arrow_downward),
                      onPressed: () {
                        setState(() {
                          _ascending = !_ascending;
                          _applyFilters();
                        });
                      },
                      tooltip: _ascending ? 'Ascending' : 'Descending',
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // User list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.person_off, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty || _filterRole != 'All'
                                  ? 'No users match the current filters'
                                  : 'No users found',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: _filteredUsers.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: user.role == 'admin' 
                                  ? Colors.amber.shade100 
                                  : Colors.blue.shade100,
                              child: Icon(
                                user.role == 'admin' ? Icons.admin_panel_settings : Icons.person,
                                color: user.role == 'admin' ? Colors.amber : Colors.blue,
                              ),
                            ),
                            title: Text(user.fullName),
                            subtitle: Text(user.email),
                            trailing: Chip(
                              label: Text(
                                user.role == 'admin' ? 'Admin' : 'User',
                                style: TextStyle(
                                  color: user.role == 'admin' ? Colors.amber.shade900 : Colors.blue.shade900,
                                ),
                              ),
                              backgroundColor: user.role == 'admin' 
                                  ? Colors.amber.shade100 
                                  : Colors.blue.shade100,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            ),
                            onTap: () => _showUserDetails(user),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}