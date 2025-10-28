#!/usr/bin/env node

/**
 * Flutter UI MCP Server
 * Provides Flutter UI component templates and best practices
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class FlutterUIServer {
  constructor() {
    this.server = new Server(
      {
        name: 'flutter-ui',
        version: '2.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    // Best practices templates cache
    this.templateCache = new Map();
    this.bestPractices = {
      performance: ['Use const constructors', 'Implement ListView.builder', 'Avoid unnecessary rebuilds'],
      accessibility: ['Add semantic labels', 'Ensure touch targets ≥48dp', 'Support screen readers'],
      responsive: ['Use MediaQuery', 'Implement breakpoints', 'Test on multiple screen sizes'],
    };

    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'generate_widget',
          description: 'Generate Flutter widget code',
          inputSchema: {
            type: 'object',
            properties: {
              widgetType: {
                type: 'string',
                enum: ['card', 'list', 'button', 'form', 'dialog', 'bottom-sheet', 'shimmer', 'custom-painter'],
                description: 'Type of widget to generate',
              },
              styling: {
                type: 'string',
                enum: ['material', 'modern', 'custom'],
                description: 'UI styling approach',
              },
            },
            required: ['widgetType'],
          },
        },
        {
          name: 'generate_responsive_layout',
          description: 'Generate responsive layout code',
          inputSchema: {
            type: 'object',
            properties: {
              layoutType: {
                type: 'string',
                enum: ['adaptive', 'responsive-grid', 'slivers', 'breakpoints'],
                description: 'Type of responsive layout',
              },
            },
            required: ['layoutType'],
          },
        },
        {
          name: 'generate_animation',
          description: 'Generate Flutter animation code',
          inputSchema: {
            type: 'object',
            properties: {
              animationType: {
                type: 'string',
                enum: ['fade', 'slide', 'scale', 'rotation', 'hero', 'custom'],
                description: 'Type of animation',
              },
            },
            required: ['animationType'],
          },
        },
        {
          name: 'generate_state_management',
          description: 'Generate state management pattern',
          inputSchema: {
            type: 'object',
            properties: {
              pattern: {
                type: 'string',
                enum: ['riverpod', 'bloc', 'provider', 'getx'],
                description: 'State management pattern',
              },
              useCase: {
                type: 'string',
                description: 'Use case description',
              },
            },
            required: ['pattern'],
          },
        },
        {
          name: 'generate_custom_widget',
          description: 'Generate custom widget with business logic',
          inputSchema: {
            type: 'object',
            properties: {
              widgetName: {
                type: 'string',
                description: 'Name of the custom widget',
              },
              features: {
                type: 'array',
                items: { type: 'string' },
                description: 'List of features to include',
              },
            },
            required: ['widgetName'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'generate_widget':
            return await this.generateWidget(args);
          case 'generate_responsive_layout':
            return await this.generateResponsiveLayout(args);
          case 'generate_animation':
            return await this.generateAnimation(args);
          case 'generate_state_management':
            return await this.generateStateManagement(args);
          case 'generate_custom_widget':
            return await this.generateCustomWidget(args);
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

  async generateWidget(args) {
    const { widgetType, styling = 'material' } = args;

    let code = '';

    if (widgetType === 'shimmer') {
      code = `
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerLoadingCard extends StatelessWidget {
  const ShimmerLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 150,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Usage:
// Add to pubspec.yaml: shimmer: ^3.0.0
// Then use: const ShimmerLoadingCard()
`;
    } else if (widgetType === 'card') {
      code = `
import 'package:flutter/material.dart';

class ModernCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  const ModernCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 16),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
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

  async generateResponsiveLayout(args) {
    const { layoutType } = args;

    let code = '';

    if (layoutType === 'responsive-grid') {
      code = `
import 'package:flutter/material.dart';

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        
        // Determine columns based on width
        int columns;
        if (width < 600) {
          columns = 1; // Mobile
        } else if (width < 900) {
          columns = 2; // Tablet
        } else if (width < 1200) {
          columns = 3; // Desktop small
        } else {
          columns = 4; // Desktop large
        }

        return GridView.builder(
          padding: EdgeInsets.all(spacing),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 1,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}

// Usage:
// ResponsiveGrid(
//   children: List.generate(
//     20,
//     (index) => Card(
//       child: Center(child: Text('Item \$index')),
//     ),
//   ),
// )
`;
    } else if (layoutType === 'breakpoints') {
      code = `
import 'package:flutter/material.dart';

enum DeviceType { mobile, tablet, desktop }

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext, DeviceType) builder;
  final double mobileBreakpoint;
  final double tabletBreakpoint;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
    this.mobileBreakpoint = 600,
    this.tabletBreakpoint = 900,
  });

  DeviceType getDeviceType(double width) {
    if (width < mobileBreakpoint) return DeviceType.mobile;
    if (width < tabletBreakpoint) return DeviceType.tablet;
    return DeviceType.desktop;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final deviceType = getDeviceType(constraints.maxWidth);
        return builder(context, deviceType);
      },
    );
  }
}

// Usage:
// ResponsiveBuilder(
//   builder: (context, deviceType) {
//     switch (deviceType) {
//       case DeviceType.mobile:
//         return MobileLayout();
//       case DeviceType.tablet:
//         return TabletLayout();
//       case DeviceType.desktop:
//         return DesktopLayout();
//     }
//   },
// )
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

  async generateAnimation(args) {
    const { animationType } = args;

    let code = '';

    if (animationType === 'fade') {
      code = `
import 'package:flutter/material.dart';

class FadeInWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;

  const FadeInWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 500),
    this.delay = Duration.zero,
  });

  @override
  State<FadeInWidget> createState() => _FadeInWidgetState();
}

class _FadeInWidgetState extends State<FadeInWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: widget.child,
    );
  }
}
`;
    } else if (animationType === 'hero') {
      code = `
import 'package:flutter/material.dart';

// Source Screen
class SourceScreen extends StatelessWidget {
  const SourceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Source')),
      body: Center(
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DestinationScreen(),
              ),
            );
          },
          child: Hero(
            tag: 'image-hero',
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: const DecorationImage(
                  image: NetworkImage('https://via.placeholder.com/150'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Destination Screen
class DestinationScreen extends StatelessWidget {
  const DestinationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Destination')),
      body: Center(
        child: Hero(
          tag: 'image-hero',
          child: Container(
            width: double.infinity,
            height: 300,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://via.placeholder.com/300'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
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

  async generateStateManagement(args) {
    const { pattern, useCase = 'counter' } = args;

    let code = '';

    if (pattern === 'riverpod') {
      code = `
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// 1. Create a StateNotifier
class CounterNotifier extends StateNotifier<int> {
  CounterNotifier() : super(0);

  void increment() => state++;
  void decrement() => state--;
  void reset() => state = 0;
}

// 2. Create a Provider
final counterProvider = StateNotifierProvider<CounterNotifier, int>((ref) {
  return CounterNotifier();
});

// 3. Use in Widget
class CounterScreen extends ConsumerWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);
    final counterNotifier = ref.read(counterProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Riverpod Counter')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '\$count',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  onPressed: counterNotifier.decrement,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 20),
                FloatingActionButton(
                  onPressed: counterNotifier.increment,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 4. Wrap app with ProviderScope
// void main() {
//   runApp(
//     const ProviderScope(
//       child: MyApp(),
//     ),
//   );
// }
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

  async generateCustomWidget(args) {
    const { widgetName, features = [] } = args;

    const code = `
import 'package:flutter/material.dart';

class ${widgetName} extends StatefulWidget {
  const ${widgetName}({super.key});

  @override
  State<${widgetName}> createState() => _${widgetName}State();
}

class _${widgetName}State extends State<${widgetName}> {
  @override
  void initState() {
    super.initState();
    // Initialize your state here
  }

  @override
  void dispose() {
    // Clean up resources
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // Your widget implementation
      child: const Placeholder(),
    );
  }
}
`;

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
    console.error('Flutter UI MCP server running on stdio');
  }
}

const server = new FlutterUIServer();
server.run().catch(console.error);
