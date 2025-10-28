#!/usr/bin/env node

/**
 * Error Monitor MCP Server v2.0.0
 * Analyzes and provides solutions for common errors
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class ErrorMonitorServer {
  constructor() {
    this.server = new Server(
      {
        name: 'error-monitor',
        version: '2.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    // Smart caching for error solutions
    this.cache = new Map();
    this.cacheExpiry = 600000; // 10 minutes for error patterns
    
    this.errorDatabase = this.buildErrorDatabase();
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
    if (this.cache.size > 200) {
      const firstKey = this.cache.keys().next().value;
      this.cache.delete(firstKey);
    }
  }

  buildErrorDatabase() {
    return {
      flutter: {
        'MissingPluginException': {
          cause: 'Flutter plugin not properly registered or hot restart needed',
          solution: 'Run `flutter clean && flutter pub get` then restart the app (not hot restart)',
          preventionTips: ['Always rebuild after adding new plugins', 'Check platform-specific setup in plugin documentation'],
        },
        'RenderFlex overflowed': {
          cause: 'Widget dimensions exceed available space',
          solution: 'Wrap widget in Expanded, Flexible, or SingleChildScrollView',
          codeExample: `
// Instead of:
Row(
  children: [
    Text('Long text that might overflow...'),
  ],
)

// Use:
Row(
  children: [
    Expanded(
      child: Text('Long text that might overflow...'),
    ),
  ],
)`,
        },
        'setState() called after dispose()': {
          cause: 'Async operation completes after widget is removed from tree',
          solution: 'Check mounted before calling setState',
          codeExample: `
Future<void> fetchData() async {
  final data = await api.getData();
  if (mounted) {  // Check if widget still in tree
    setState(() {
      _data = data;
    });
  }
}`,
        },
        'Null check operator used on a null value': {
          cause: 'Using ! operator on null value',
          solution: 'Use null-safety operators properly',
          codeExample: `
// Instead of:
final value = nullableValue!;  // Crashes if null

// Use one of:
final value = nullableValue ?? defaultValue;  // Provide default
final value = nullableValue;  // Keep nullable
if (nullableValue != null) {  // Check first
  final value = nullableValue;
}`,
        },
      },
      firebase: {
        'PERMISSION_DENIED': {
          cause: 'Firestore security rules rejecting the operation',
          solution: 'Update security rules or ensure user is authenticated',
          codeExample: `
// Check security rules:
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}`,
        },
        'UNAUTHENTICATED': {
          cause: 'User not authenticated or token expired',
          solution: 'Implement authentication check before operations',
          codeExample: `
final user = FirebaseAuth.instance.currentUser;
if (user == null) {
  // Redirect to login
  Navigator.pushNamed(context, '/login');
  return;
}
// Proceed with authenticated operation`,
        },
      },
      riverpod: {
        'ProviderNotFoundException': {
          cause: 'Provider not found in ancestor ProviderScope',
          solution: 'Ensure ProviderScope wraps your app',
          codeExample: `
void main() {
  runApp(
    ProviderScope(  // Must wrap app
      child: MyApp(),
    ),
  );
}`,
        },
        'StateError: Bad state: No element': {
          cause: 'Accessing provider that hasn\'t been initialized',
          solution: 'Use autoDispose or ensure provider is properly initialized',
          codeExample: `
// Use autoDispose for temporary state
final myProvider = StateProvider.autoDispose<String>((ref) {
  return 'initial';
});`,
        },
      },
    };
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'analyze_error',
          description: 'Analyze an error message and provide solutions',
          inputSchema: {
            type: 'object',
            properties: {
              errorMessage: {
                type: 'string',
                description: 'The error message or stack trace',
              },
              context: {
                type: 'string',
                description: 'Additional context (e.g., "Flutter widget", "Firebase auth")',
              },
            },
            required: ['errorMessage'],
          },
        },
        {
          name: 'get_error_solution',
          description: 'Get solution for a known error pattern',
          inputSchema: {
            type: 'object',
            properties: {
              errorType: {
                type: 'string',
                description: 'Type of error (e.g., "MissingPluginException", "PERMISSION_DENIED")',
              },
              category: {
                type: 'string',
                enum: ['flutter', 'firebase', 'riverpod', 'dart'],
                description: 'Error category',
              },
            },
            required: ['errorType'],
          },
        },
        {
          name: 'suggest_debugging_steps',
          description: 'Get debugging steps for a problem',
          inputSchema: {
            type: 'object',
            properties: {
              problemDescription: {
                type: 'string',
                description: 'Description of the problem',
              },
              technology: {
                type: 'string',
                enum: ['flutter', 'firebase', 'riverpod', 'general'],
                description: 'Technology stack',
              },
            },
            required: ['problemDescription', 'technology'],
          },
        },
        {
          name: 'check_common_issues',
          description: 'Check for common issues in error patterns',
          inputSchema: {
            type: 'object',
            properties: {
              errorLog: {
                type: 'string',
                description: 'Full error log or stack trace',
              },
            },
            required: ['errorLog'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'analyze_error':
            return await this.analyzeError(args);
          case 'get_error_solution':
            return await this.getErrorSolution(args);
          case 'suggest_debugging_steps':
            return await this.suggestDebuggingSteps(args);
          case 'check_common_issues':
            return await this.checkCommonIssues(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Error: ${error.message}`,
            },
          ],
          isError: true,
        };
      }
    });
  }

  async analyzeError(args) {
    const { errorMessage, context = '' } = args;
    const cacheKey = `analyze_${errorMessage.substring(0, 50)}`;
    
    const cached = this.getCached(cacheKey);
    if (cached) return cached;

    // Pattern matching for known errors
    let category = 'general';
    let errorType = '';
    let solution = null;

    // Detect category from error message
    if (errorMessage.includes('Firebase') || errorMessage.includes('Firestore')) {
      category = 'firebase';
    } else if (errorMessage.includes('Provider') || errorMessage.includes('Riverpod')) {
      category = 'riverpod';
    } else if (errorMessage.includes('Flutter') || errorMessage.includes('Widget')) {
      category = 'flutter';
    }

    // Find matching error pattern
    for (const [key, value] of Object.entries(this.errorDatabase[category] || {})) {
      if (errorMessage.includes(key)) {
        errorType = key;
        solution = value;
        break;
      }
    }

    let response = `## Error Analysis\n\n`;
    response += `**Category**: ${category}\n`;
    response += `**Error Type**: ${errorType || 'Unknown'}\n\n`;

    if (solution) {
      response += `### Cause\n${solution.cause}\n\n`;
      response += `### Solution\n${solution.solution}\n\n`;
      
      if (solution.codeExample) {
        response += `### Code Example\n\`\`\`dart${solution.codeExample}\`\`\`\n\n`;
      }
      
      if (solution.preventionTips) {
        response += `### Prevention Tips\n`;
        solution.preventionTips.forEach(tip => {
          response += `- ${tip}\n`;
        });
      }
    } else {
      response += `### General Debugging Steps\n`;
      response += `1. Check the full stack trace for the exact line causing the error\n`;
      response += `2. Verify all dependencies are up to date\n`;
      response += `3. Try \`flutter clean && flutter pub get\`\n`;
      response += `4. Restart the IDE and emulator\n`;
      response += `5. Check for similar issues on GitHub/StackOverflow\n\n`;
      
      response += `**Error Message**: ${errorMessage}\n`;
      response += `**Context**: ${context}\n`;
    }

    const result = {
      content: [
        {
          type: 'text',
          text: response,
        },
      ],
    };

    this.setCache(cacheKey, result);
    return result;
  }

  async getErrorSolution(args) {
    const { errorType, category = 'flutter' } = args;

    const solution = this.errorDatabase[category]?.[errorType];

    if (!solution) {
      return {
        content: [
          {
            type: 'text',
            text: `No specific solution found for "${errorType}" in category "${category}". Try the analyze_error tool with the full error message.`,
          },
        ],
      };
    }

    let response = `## ${errorType}\n\n`;
    response += `**Cause**: ${solution.cause}\n\n`;
    response += `**Solution**: ${solution.solution}\n\n`;
    
    if (solution.codeExample) {
      response += `### Code Example\n\`\`\`dart${solution.codeExample}\`\`\`\n\n`;
    }
    
    if (solution.preventionTips) {
      response += `### Prevention Tips\n`;
      solution.preventionTips.forEach(tip => {
        response += `- ${tip}\n`;
      });
    }

    return {
      content: [
        {
          type: 'text',
          text: response,
        },
      ],
    };
  }

  async suggestDebuggingSteps(args) {
    const { problemDescription, technology } = args;

    const steps = {
      flutter: [
        'Run `flutter doctor` to check environment',
        'Try `flutter clean && flutter pub get`',
        'Check for null safety issues',
        'Verify widget tree structure',
        'Use Flutter DevTools to inspect state',
        'Add print statements or debugger breakpoints',
        'Check hot reload vs full restart requirements',
      ],
      firebase: [
        'Verify Firebase initialization in main.dart',
        'Check Firestore security rules',
        'Verify network connectivity',
        'Check authentication state',
        'Review Firebase console for errors',
        'Test with emulators first',
        'Check API keys and configuration',
      ],
      riverpod: [
        'Ensure ProviderScope wraps app',
        'Check provider dependencies',
        'Verify ref lifecycle',
        'Use ProviderObserver for debugging',
        'Check autoDispose behavior',
        'Review provider invalidation logic',
      ],
      general: [
        'Reproduce the issue consistently',
        'Check recent code changes',
        'Review error logs thoroughly',
        'Test in isolation',
        'Search for similar issues online',
        'Check dependency versions',
      ],
    };

    const selectedSteps = steps[technology] || steps.general;

    let response = `## Debugging Steps for: ${problemDescription}\n\n`;
    response += `**Technology**: ${technology}\n\n`;
    response += `### Recommended Steps\n\n`;
    
    selectedSteps.forEach((step, index) => {
      response += `${index + 1}. ${step}\n`;
    });

    response += `\n### Additional Resources\n`;
    response += `- Flutter DevTools: https://docs.flutter.dev/development/tools/devtools\n`;
    response += `- Firebase Debug: https://firebase.google.com/docs/firestore/security/get-started\n`;
    response += `- Riverpod Docs: https://riverpod.dev\n`;

    return {
      content: [
        {
          type: 'text',
          text: response,
        },
      ],
    };
  }

  async checkCommonIssues(args) {
    const { errorLog } = args;

    const issues = [];

    // Check for common patterns
    if (errorLog.includes('MissingPluginException')) {
      issues.push({
        type: 'MissingPluginException',
        severity: 'HIGH',
        fix: 'Run `flutter clean && flutter pub get` then restart the app',
      });
    }

    if (errorLog.includes('setState() called after dispose()')) {
      issues.push({
        type: 'setState after dispose',
        severity: 'MEDIUM',
        fix: 'Check `mounted` before calling setState in async operations',
      });
    }

    if (errorLog.includes('PERMISSION_DENIED')) {
      issues.push({
        type: 'Firebase Permission Denied',
        severity: 'HIGH',
        fix: 'Update Firestore security rules or check authentication',
      });
    }

    if (errorLog.includes('RenderFlex overflowed')) {
      issues.push({
        type: 'Layout Overflow',
        severity: 'LOW',
        fix: 'Wrap widget in Expanded, Flexible, or make scrollable',
      });
    }

    if (errorLog.includes('Null check operator')) {
      issues.push({
        type: 'Null Safety Violation',
        severity: 'HIGH',
        fix: 'Use null-aware operators (?., ??, !) correctly',
      });
    }

    let response = `## Common Issues Detected\n\n`;
    
    if (issues.length === 0) {
      response += `No common known issues detected in the error log.\n\n`;
      response += `For detailed analysis, use the \`analyze_error\` tool with specific error messages.`;
    } else {
      response += `Found ${issues.length} known issue(s):\n\n`;
      
      issues.forEach((issue, index) => {
        response += `### ${index + 1}. ${issue.type} [${issue.severity}]\n`;
        response += `**Fix**: ${issue.fix}\n\n`;
      });
    }

    return {
      content: [
        {
          type: 'text',
          text: response,
        },
      ],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Error Monitor MCP server running on stdio');
  }
}

const server = new ErrorMonitorServer();
server.run().catch(console.error);
