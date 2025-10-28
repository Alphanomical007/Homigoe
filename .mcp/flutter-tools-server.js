#!/usr/bin/env node

/**
 * Flutter Tools MCP Server v2.0.0
 * Provides Flutter development tools and best practices
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');
const { exec } = require('child_process');
const { promisify } = require('util');

const execAsync = promisify(exec);

class FlutterToolsServer {
  constructor() {
    this.server = new Server(
      {
        name: 'flutter-tools',
        version: '2.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    // Smart caching for analysis results
    this.cache = new Map();
    this.cacheExpiry = 3000; // 3 seconds for fast-changing data
    
    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  getCached(key) {
    const cached = this.cache.get(key);
    if (cached && Date.now() - cached.timestamp < this.cacheExpiry) {
      return cached.data;
    }
    return null;
  }

  setCache(key, data) {
    this.cache.set(key, { data, timestamp: Date.now() });
    if (this.cache.size > 100) {
      const firstKey = this.cache.keys().next().value;
      this.cache.delete(firstKey);
    }
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'flutter_analyze',
          description: 'Run Flutter analyze on a project or specific files',
          inputSchema: {
            type: 'object',
            properties: {
              projectPath: {
                type: 'string',
                description: 'Path to Flutter project (default: current directory)',
              },
              specificFiles: {
                type: 'array',
                items: { type: 'string' },
                description: 'Specific files to analyze',
              },
            },
          },
        },
        {
          name: 'flutter_format',
          description: 'Format Flutter/Dart code according to style guidelines',
          inputSchema: {
            type: 'object',
            properties: {
              projectPath: {
                type: 'string',
                description: 'Path to Flutter project',
              },
              dryRun: {
                type: 'boolean',
                description: 'Show what would be formatted without making changes',
              },
            },
          },
        },
        {
          name: 'flutter_test',
          description: 'Run Flutter tests with detailed output',
          inputSchema: {
            type: 'object',
            properties: {
              projectPath: {
                type: 'string',
                description: 'Path to Flutter project',
              },
              testPath: {
                type: 'string',
                description: 'Specific test file or directory',
              },
              coverage: {
                type: 'boolean',
                description: 'Generate coverage report',
              },
            },
          },
        },
        {
          name: 'flutter_doctor',
          description: 'Check Flutter environment and dependencies',
          inputSchema: {
            type: 'object',
            properties: {
              verbose: {
                type: 'boolean',
                description: 'Show detailed information',
              },
            },
          },
        },
        {
          name: 'flutter_pub_get',
          description: 'Get Flutter dependencies',
          inputSchema: {
            type: 'object',
            properties: {
              projectPath: {
                type: 'string',
                description: 'Path to Flutter project',
              },
            },
          },
        },
        {
          name: 'flutter_pub_outdated',
          description: 'Check for outdated dependencies',
          inputSchema: {
            type: 'object',
            properties: {
              projectPath: {
                type: 'string',
                description: 'Path to Flutter project',
              },
            },
          },
        },
        {
          name: 'flutter_clean',
          description: 'Clean Flutter build artifacts',
          inputSchema: {
            type: 'object',
            properties: {
              projectPath: {
                type: 'string',
                description: 'Path to Flutter project',
              },
            },
          },
        },
        {
          name: 'generate_riverpod_provider',
          description: 'Generate Riverpod provider boilerplate code',
          inputSchema: {
            type: 'object',
            properties: {
              providerType: {
                type: 'string',
                enum: ['StateProvider', 'StateNotifierProvider', 'FutureProvider', 'StreamProvider', 'Provider'],
                description: 'Type of Riverpod provider',
              },
              name: {
                type: 'string',
                description: 'Provider name (e.g., "userAuth", "bookingList")',
              },
              dataType: {
                type: 'string',
                description: 'Data type the provider manages',
              },
            },
            required: ['providerType', 'name'],
          },
        },
        {
          name: 'generate_test_boilerplate',
          description: 'Generate unit/widget test boilerplate',
          inputSchema: {
            type: 'object',
            properties: {
              testType: {
                type: 'string',
                enum: ['unit', 'widget', 'integration'],
                description: 'Type of test',
              },
              className: {
                type: 'string',
                description: 'Class or widget name to test',
              },
              withMocks: {
                type: 'boolean',
                description: 'Include mock setup',
              },
            },
            required: ['testType', 'className'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'flutter_analyze':
            return await this.flutterAnalyze(args);
          case 'flutter_format':
            return await this.flutterFormat(args);
          case 'flutter_test':
            return await this.flutterTest(args);
          case 'flutter_doctor':
            return await this.flutterDoctor(args);
          case 'flutter_pub_get':
            return await this.flutterPubGet(args);
          case 'flutter_pub_outdated':
            return await this.flutterPubOutdated(args);
          case 'flutter_clean':
            return await this.flutterClean(args);
          case 'generate_riverpod_provider':
            return await this.generateRiverpodProvider(args);
          case 'generate_test_boilerplate':
            return await this.generateTestBoilerplate(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Error: ${error.message}\nStack: ${error.stack}`,
            },
          ],
          isError: true,
        };
      }
    });
  }

  async flutterAnalyze(args) {
    const { projectPath = '.', specificFiles = [] } = args;
    const cacheKey = `analyze_${projectPath}`;
    
    const cached = this.getCached(cacheKey);
    if (cached) return cached;

    try {
      const filesArg = specificFiles.length > 0 ? specificFiles.join(' ') : '';
      const { stdout, stderr } = await execAsync(
        `cd "${projectPath}" && flutter analyze ${filesArg}`,
        { maxBuffer: 1024 * 1024 * 10 }
      );

      const result = {
        content: [
          {
            type: 'text',
            text: `Flutter Analysis Results:\n\n${stdout}\n${stderr}`,
          },
        ],
      };

      this.setCache(cacheKey, result);
      return result;
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Analysis found issues:\n\n${error.stdout || error.message}`,
          },
        ],
      };
    }
  }

  async flutterFormat(args) {
    const { projectPath = '.', dryRun = false } = args;

    try {
      const dryRunFlag = dryRun ? '--dry-run' : '';
      const { stdout, stderr } = await execAsync(
        `cd "${projectPath}" && dart format ${dryRunFlag} .`
      );

      return {
        content: [
          {
            type: 'text',
            text: `Format Results:\n\n${stdout}\n${stderr || 'All files formatted successfully!'}`,
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Format error: ${error.message}`,
          },
        ],
        isError: true,
      };
    }
  }

  async flutterTest(args) {
    const { projectPath = '.', testPath = '', coverage = false } = args;

    try {
      const coverageFlag = coverage ? '--coverage' : '';
      const { stdout, stderr } = await execAsync(
        `cd "${projectPath}" && flutter test ${testPath} ${coverageFlag}`,
        { maxBuffer: 1024 * 1024 * 10 }
      );

      return {
        content: [
          {
            type: 'text',
            text: `Test Results:\n\n${stdout}\n${stderr}`,
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Test execution:\n\n${error.stdout || error.message}`,
          },
        ],
      };
    }
  }

  async flutterDoctor(args) {
    const { verbose = false } = args;
    const cacheKey = 'doctor';
    
    const cached = this.getCached(cacheKey);
    if (cached) return cached;

    try {
      const verboseFlag = verbose ? '-v' : '';
      const { stdout } = await execAsync(`flutter doctor ${verboseFlag}`);

      const result = {
        content: [
          {
            type: 'text',
            text: `Flutter Environment:\n\n${stdout}`,
          },
        ],
      };

      this.setCache(cacheKey, result);
      return result;
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Doctor check:\n\n${error.stdout || error.message}`,
          },
        ],
      };
    }
  }

  async flutterPubGet(args) {
    const { projectPath = '.' } = args;

    try {
      const { stdout, stderr } = await execAsync(`cd "${projectPath}" && flutter pub get`);

      return {
        content: [
          {
            type: 'text',
            text: `Dependencies installed:\n\n${stdout}\n${stderr}`,
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Pub get error: ${error.message}`,
          },
        ],
        isError: true,
      };
    }
  }

  async flutterPubOutdated(args) {
    const { projectPath = '.' } = args;

    try {
      const { stdout } = await execAsync(`cd "${projectPath}" && flutter pub outdated`);

      return {
        content: [
          {
            type: 'text',
            text: `Outdated Dependencies:\n\n${stdout}`,
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Check outdated:\n\n${error.stdout || 'All dependencies up to date!'}`,
          },
        ],
      };
    }
  }

  async flutterClean(args) {
    const { projectPath = '.' } = args;

    try {
      const { stdout } = await execAsync(`cd "${projectPath}" && flutter clean`);

      return {
        content: [
          {
            type: 'text',
            text: `Clean complete:\n\n${stdout}`,
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Clean error: ${error.message}`,
          },
        ],
        isError: true,
      };
    }
  }

  async generateRiverpodProvider(args) {
    const { providerType, name, dataType = 'dynamic' } = args;
    const cacheKey = `provider_${providerType}_${name}`;
    
    const cached = this.getCached(cacheKey);
    if (cached) return cached;

    let code = '';

    switch (providerType) {
      case 'StateProvider':
        code = `
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ${name}Provider = StateProvider<${dataType}>((ref) {
  return /* initial value */;
});

// Usage in widget:
// final ${name} = ref.watch(${name}Provider);
// To update: ref.read(${name}Provider.notifier).state = newValue;
`;
        break;

      case 'StateNotifierProvider':
        code = `
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ${name.charAt(0).toUpperCase() + name.slice(1)}Notifier extends StateNotifier<${dataType}> {
  ${name.charAt(0).toUpperCase() + name.slice(1)}Notifier() : super(/* initial state */);

  void updateState(${dataType} newState) {
    state = newState;
  }
}

final ${name}Provider = StateNotifierProvider<${name.charAt(0).toUpperCase() + name.slice(1)}Notifier, ${dataType}>((ref) {
  return ${name.charAt(0).toUpperCase() + name.slice(1)}Notifier();
});

// Usage:
// final ${name} = ref.watch(${name}Provider);
// ref.read(${name}Provider.notifier).updateState(newState);
`;
        break;

      case 'FutureProvider':
        code = `
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ${name}Provider = FutureProvider<${dataType}>((ref) async {
  // Fetch data asynchronously
  return /* async operation */;
});

// Usage:
// final ${name}Async = ref.watch(${name}Provider);
// ${name}Async.when(
//   data: (data) => Text(data.toString()),
//   loading: () => CircularProgressIndicator(),
//   error: (err, stack) => Text('Error: \$err'),
// )
`;
        break;

      case 'StreamProvider':
        code = `
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ${name}Provider = StreamProvider<${dataType}>((ref) {
  // Return a stream
  return /* Stream<${dataType}> */;
});

// Usage:
// final ${name}Async = ref.watch(${name}Provider);
// ${name}Async.when(
//   data: (data) => Text(data.toString()),
//   loading: () => CircularProgressIndicator(),
//   error: (err, stack) => Text('Error: \$err'),
// )
`;
        break;

      case 'Provider':
        code = `
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ${name}Provider = Provider<${dataType}>((ref) {
  return /* computed or injected value */;
});

// Usage:
// final ${name} = ref.watch(${name}Provider);
`;
        break;
    }

    const result = {
      content: [
        {
          type: 'text',
          text: code,
        },
      ],
    };

    this.setCache(cacheKey, result);
    return result;
  }

  async generateTestBoilerplate(args) {
    const { testType, className, withMocks = false } = args;

    let code = '';

    if (testType === 'unit') {
      code = `
import 'package:flutter_test/flutter_test.dart';
${withMocks ? "import 'package:mockito/mockito.dart';" : ''}

void main() {
  group('${className}', () {
    ${withMocks ? 'late Mock${className}Dependency mockDependency;' : ''}

    setUp(() {
      ${withMocks ? 'mockDependency = Mock${className}Dependency();' : '// Setup test data'}
    });

    tearDown(() {
      // Cleanup
    });

    test('should do something', () {
      // Arrange
      final instance = ${className}();

      // Act
      final result = instance.someMethod();

      // Assert
      expect(result, equals(expectedValue));
    });
  });
}
`;
    } else if (testType === 'widget') {
      code = `
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
${withMocks ? "import 'package:flutter_riverpod/flutter_riverpod.dart';" : ''}

void main() {
  testWidgets('${className} should render correctly', (WidgetTester tester) async {
    // Build the widget
    await tester.pumpWidget(
      ${withMocks ? 'ProviderScope(\n        child: ' : ''}MaterialApp(
        home: ${className}(),
      )${withMocks ? ',\n      )' : ''},
    );

    // Wait for animations
    await tester.pumpAndSettle();

    // Find widgets
    expect(find.byType(${className}), findsOneWidget);
    expect(find.text('Expected Text'), findsOneWidget);

    // Interact with widgets
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    // Verify state changes
    expect(find.text('New State'), findsOneWidget);
  });
}
`;
    } else if (testType === 'integration') {
      code = `
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('${className} integration test', (WidgetTester tester) async {
    // Launch app
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();

    // Navigate and interact
    await tester.tap(find.text('Button'));
    await tester.pumpAndSettle();

    // Verify end-to-end flow
    expect(find.text('Success'), findsOneWidget);
  });
}
`;
    }

    return {
      content: [
        {
          type: 'text',
          text: code,
        },
      ],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Flutter Tools MCP server running on stdio');
  }
}

const server = new FlutterToolsServer();
server.run().catch(console.error);
