import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Standalone script to import services from CSV to Firestore
/// 
/// Usage:
/// 1. Place your Services.csv file in the same directory as this script
/// 2. Update the Firebase project configuration
/// 3. Run: dart import_services.dart
/// 
/// CSV Format Expected:
/// serviceName,description,basePrice,priceModel,priceDetails,icon,category,estimatedDurationMinutes,requiredSkills
/// 
/// Example CSV row:
/// House Cleaning,Complete house cleaning service,5000,fixed,Starting from ₹5000,cleaning_services,Cleaning,120,"Deep Cleaning,Surface Cleaning"

class ServiceImporter {
  late FirebaseFirestore _firestore;

  /// Initialize Firebase and Firestore
  Future<void> initialize() async {
    // Initialize Firebase - you may need to configure this for your project
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'your-api-key',
        appId: 'your-app-id',
        messagingSenderId: 'your-sender-id',
        projectId: 'your-project-id',
        authDomain: 'your-project-id.firebaseapp.com',
        storageBucket: 'your-project-id.appspot.com',
      ),
    );
    
    _firestore = FirebaseFirestore.instance;
    print('✅ Firebase initialized successfully');
  }

  /// Read and parse the CSV file
  Future<List<Map<String, dynamic>>> readCsvFile(String filePath) async {
    final file = File(filePath);
    
    if (!await file.exists()) {
      throw Exception('CSV file not found at: $filePath');
    }

    final contents = await file.readAsString();
    final lines = const LineSplitter().convert(contents);
    
    if (lines.isEmpty) {
      throw Exception('CSV file is empty');
    }

    // Parse header row
    final headers = lines[0].split(',').map((h) => h.trim()).toList();
    print('📋 CSV Headers: ${headers.join(', ')}');
    
    final services = <Map<String, dynamic>>[];
    
    // Parse data rows
    for (int i = 1; i < lines.length; i++) {
      final values = _parseCsvLine(lines[i]);
      
      if (values.length != headers.length) {
        print('⚠️  Skipping row ${i + 1}: Column count mismatch');
        continue;
      }
      
      final serviceData = <String, dynamic>{};
      
      for (int j = 0; j < headers.length; j++) {
        serviceData[headers[j]] = values[j].trim();
      }
      
      services.add(_processServiceData(serviceData));
    }
    
    print('✅ Parsed ${services.length} services from CSV');
    return services;
  }

  /// Parse a CSV line handling quoted values and commas within quotes
  List<String> _parseCsvLine(String line) {
    final values = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;
    
    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      
      if (char == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          // Handle escaped quotes
          buffer.write('"');
          i++; // Skip next quote
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        values.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    
    values.add(buffer.toString());
    return values;
  }

  /// Process and validate service data from CSV
  Map<String, dynamic> _processServiceData(Map<String, dynamic> data) {
    final now = DateTime.now();
    
    // Convert string values to appropriate types
    final basePrice = int.tryParse(data['basePrice']?.toString() ?? '0') ?? 0;
    final estimatedDuration = int.tryParse(data['estimatedDurationMinutes']?.toString() ?? '60') ?? 60;
    
    // Parse required skills (comma-separated string to list)
    List<String> requiredSkills = [];
    final skillsString = data['requiredSkills']?.toString() ?? '';
    if (skillsString.isNotEmpty) {
      requiredSkills = skillsString
          .split(',')
          .map((skill) => skill.trim())
          .where((skill) => skill.isNotEmpty)
          .toList();
    }

    // Validate pricing model
    final validPriceModels = ['fixed', 'hourly', 'per_item', 'quote_based'];
    String priceModel = data['priceModel']?.toString().toLowerCase() ?? 'fixed';
    if (!validPriceModels.contains(priceModel)) {
      priceModel = 'fixed';
      print('⚠️  Invalid price model for ${data['serviceName']}, defaulting to "fixed"');
    }

    // Generate realistic ratings and review counts
    final random = Random();
    final rating = 4.2 + (random.nextDouble() * 0.7); // 4.2 to 4.9
    final totalBookings = 50 + random.nextInt(400); // 50 to 449

    return {
      'serviceName': data['serviceName']?.toString() ?? '',
      'description': data['description']?.toString() ?? '',
      'basePrice': basePrice,
      'priceModel': priceModel,
      'priceDetails': data['priceDetails']?.toString() ?? '',
      'icon': data['icon']?.toString() ?? 'build',
      'category': data['category']?.toString() ?? 'General',
      'isActive': true,
      'averageRating': double.parse(rating.toStringAsFixed(1)),
      'totalBookings': totalBookings,
      'estimatedDurationMinutes': estimatedDuration,
      'requiredSkills': requiredSkills,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    };
  }

  /// Import services to Firestore
  Future<void> importToFirestore(List<Map<String, dynamic>> services) async {
    final batch = _firestore.batch();
    final servicesCollection = _firestore.collection('services');
    
    int successCount = 0;
    int errorCount = 0;
    
    for (final serviceData in services) {
      try {
        // Validate required fields
        if (serviceData['serviceName']?.toString().isEmpty ?? true) {
          print('❌ Skipping service with empty name');
          errorCount++;
          continue;
        }
        
        // Create document reference with auto-generated ID
        final docRef = servicesCollection.doc();
        batch.set(docRef, serviceData);
        
        successCount++;
        print('✅ Queued: ${serviceData['serviceName']} (${serviceData['category']})');
      } catch (e) {
        print('❌ Error processing ${serviceData['serviceName']}: $e');
        errorCount++;
      }
    }
    
    // Commit the batch
    try {
      await batch.commit();
      print('\n🎉 Successfully imported $successCount services to Firestore!');
      if (errorCount > 0) {
        print('⚠️  $errorCount services failed to import');
      }
    } catch (e) {
      print('❌ Failed to commit batch to Firestore: $e');
      throw e;
    }
  }

  /// Check if services collection already has data
  Future<bool> hasExistingData() async {
    final snapshot = await _firestore.collection('services').limit(1).get();
    return snapshot.docs.isNotEmpty;
  }

  /// Clear existing services (use with caution!)
  Future<void> clearExistingServices() async {
    print('🗑️  Clearing existing services...');
    
    final batch = _firestore.batch();
    final snapshot = await _firestore.collection('services').get();
    
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    
    await batch.commit();
    print('✅ Cleared ${snapshot.docs.length} existing services');
  }
}

/// Main function to run the import
Future<void> main(List<String> arguments) async {
  final importer = ServiceImporter();
  
  try {
    print('🚀 Starting service import process...\n');
    
    // Initialize Firebase
    await importer.initialize();
    
    // Get CSV file path from arguments or use default
    final csvPath = arguments.isNotEmpty ? arguments[0] : 'Services.csv';
    
    // Check if we should clear existing data
    bool shouldClear = false;
    if (arguments.contains('--clear')) {
      shouldClear = true;
      print('⚠️  --clear flag detected. This will remove all existing services.');
      print('Type "yes" to confirm: ');
      final confirmation = stdin.readLineSync();
      if (confirmation?.toLowerCase() != 'yes') {
        print('❌ Import cancelled');
        return;
      }
    }
    
    // Check for existing data
    final hasData = await importer.hasExistingData();
    if (hasData && !shouldClear) {
      print('⚠️  Services collection already contains data.');
      print('Use --clear flag to remove existing data, or continue to add new services.');
      print('Continue? (y/n): ');
      final response = stdin.readLineSync();
      if (response?.toLowerCase() != 'y') {
        print('❌ Import cancelled');
        return;
      }
    }
    
    if (shouldClear && hasData) {
      await importer.clearExistingServices();
    }
    
    // Read and parse CSV
    final services = await importer.readCsvFile(csvPath);
    
    if (services.isEmpty) {
      print('❌ No valid services found in CSV');
      return;
    }
    
    // Import to Firestore
    await importer.importToFirestore(services);
    
    print('\n✨ Import process completed successfully!');
    
  } catch (e) {
    print('❌ Import failed: $e');
    exit(1);
  }
}