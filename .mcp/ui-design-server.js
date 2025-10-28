#!/usr/bin/env node

/**
 * UI Design MCP Server v2.0.0
 * Provides UI/UX design patterns and component generation
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class UIDesignServer {
  constructor() {
    this.server = new Server(
      {
        name: 'ui-design',
        version: '2.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    this.cache = new Map();
    this.cacheExpiry = 300000; // 5 minutes
    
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
    if (this.cache.size > 50) {
      const firstKey = this.cache.keys().next().value;
      this.cache.delete(firstKey);
    }
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'generate_ui_component',
          description: 'Generate Flutter UI component with best practices',
          inputSchema: {
            type: 'object',
            properties: {
              componentType: {
                type: 'string',
                enum: ['card', 'list_item', 'button', 'form', 'dialog', 'bottom_sheet', 'app_bar', 'navigation'],
                description: 'Type of UI component',
              },
              style: {
                type: 'string',
                enum: ['material', 'cupertino', 'custom'],
                description: 'Design system style',
              },
              features: {
                type: 'array',
                items: { type: 'string' },
                description: 'Additional features (e.g., "animated", "interactive", "loading_state")',
              },
            },
            required: ['componentType'],
          },
        },
        {
          name: 'get_design_pattern',
          description: 'Get UI/UX design pattern recommendations',
          inputSchema: {
            type: 'object',
            properties: {
              patternType: {
                type: 'string',
                enum: ['navigation', 'data_display', 'user_input', 'feedback', 'loading'],
                description: 'Type of design pattern',
              },
              context: {
                type: 'string',
                description: 'Context or use case',
              },
            },
            required: ['patternType'],
          },
        },
        {
          name: 'generate_color_scheme',
          description: 'Generate Material color scheme with accessibility',
          inputSchema: {
            type: 'object',
            properties: {
              primaryColor: {
                type: 'string',
                description: 'Primary color hex code (e.g., "#2196F3")',
              },
              appType: {
                type: 'string',
                enum: ['professional', 'playful', 'elegant', 'energetic'],
                description: 'App personality type',
              },
            },
            required: ['primaryColor'],
          },
        },
        {
          name: 'get_responsive_layout',
          description: 'Get responsive layout patterns for different screen sizes',
          inputSchema: {
            type: 'object',
            properties: {
              layoutType: {
                type: 'string',
                enum: ['grid', 'list', 'dashboard', 'detail_view'],
                description: 'Type of layout',
              },
            },
            required: ['layoutType'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'generate_ui_component':
            return await this.generateUIComponent(args);
          case 'get_design_pattern':
            return await this.getDesignPattern(args);
          case 'generate_color_scheme':
            return await this.generateColorScheme(args);
          case 'get_responsive_layout':
            return await this.getResponsiveLayout(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [{ type: 'text', text: `Error: ${error.message}` }],
          isError: true,
        };
      }
    });
  }

  async generateUIComponent(args) {
    const { componentType, style = 'material', features = [] } = args;
    const cacheKey = `component_${componentType}_${style}`;
    
    const cached = this.getCached(cacheKey);
    if (cached) return cached;

    let code = '';

    if (componentType === 'card') {
      code = `
import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  ${features.includes('image') ? 'final String? imageUrl;' : ''}
  ${features.includes('loading_state') ? 'final bool isLoading;' : ''}

  const CustomCard({
    Key? key,
    required this.title,
    required this.subtitle,
    this.onTap,
    ${features.includes('image') ? 'this.imageUrl,' : ''}
    ${features.includes('loading_state') ? 'this.isLoading = false,' : ''}
  }) : super(key: key);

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
          padding: const EdgeInsets.all(16.0),
          child: ${features.includes('loading_state') ? 'isLoading\n            ? const Center(child: CircularProgressIndicator())\n            : ' : ''}Row(
            children: [
              ${features.includes('image') ? `
              if (imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl!,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(width: 16),` : ''}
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
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              ${features.includes('interactive') ? `
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),` : ''}
            ],
          ),
        ),
      ),
    );
  }
}
`;
    } else if (componentType === 'button') {
      code = `
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const CustomButton({
    Key? key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );
  }
}
`;
    }

    const result = {
      content: [{ type: 'text', text: code }],
    };

    this.setCache(cacheKey, result);
    return result;
  }

  async getDesignPattern(args) {
    const { patternType, context = '' } = args;

    const patterns = {
      navigation: `
## Navigation Patterns

### Bottom Navigation (2-5 destinations)
Best for: Main app sections, frequent switching
\`\`\`dart
BottomNavigationBar(
  currentIndex: _selectedIndex,
  onTap: _onItemTapped,
  type: BottomNavigationBarType.fixed,
  items: const [
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
    BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
  ],
)
\`\`\`

### Navigation Drawer (6+ destinations)
Best for: Secondary navigation, settings, account management
\`\`\`dart
Drawer(
  child: ListView(
    children: [
      UserAccountsDrawerHeader(...),
      ListTile(leading: Icon(Icons.home), title: Text('Home')),
      Divider(),
      ListTile(leading: Icon(Icons.settings), title: Text('Settings')),
    ],
  ),
)
\`\`\`

### Tab Bar (2-6 related views)
Best for: Peer views, category switching
\`\`\`dart
TabBar(
  controller: _tabController,
  tabs: [
    Tab(icon: Icon(Icons.local_offer), text: 'Services'),
    Tab(icon: Icon(Icons.history), text: 'History'),
  ],
)
\`\`\`
`,
      loading: `
## Loading State Patterns

### Shimmer Loading (Skeleton Screen)
Best for: List/grid content, better UX than spinners
\`\`\`dart
Shimmer.fromColors(
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
  child: ListView.builder(
    itemCount: 5,
    itemBuilder: (context, index) => Card(...),
  ),
)
\`\`\`

### Progressive Loading
Best for: Large datasets, infinite scroll
\`\`\`dart
ListView.builder(
  itemCount: items.length + 1,
  itemBuilder: (context, index) {
    if (index == items.length) {
      return isLoading ? CircularProgressIndicator() : SizedBox();
    }
    return ItemCard(item: items[index]);
  },
)
\`\`\`

### Pull to Refresh
Best for: Data that updates frequently
\`\`\`dart
RefreshIndicator(
  onRefresh: _handleRefresh,
  child: ListView(...),
)
\`\`\`
`,
    };

    return {
      content: [{ type: 'text', text: patterns[patternType] || 'Pattern not found' }],
    };
  }

  async generateColorScheme(args) {
    const { primaryColor, appType = 'professional' } = args;

    const scheme = `
## Material Color Scheme

### Primary Color: ${primaryColor}

\`\`\`dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Color(${primaryColor.replace('#', '0xFF')}),
    brightness: Brightness.light,
  ),
  // Or manually define:
  colorScheme: ColorScheme.light(
    primary: Color(${primaryColor.replace('#', '0xFF')}),
    onPrimary: Colors.white,
    secondary: Color(0xFF03DAC6),
    onSecondary: Colors.black,
    error: Color(0xFFB00020),
    onError: Colors.white,
    background: Color(0xFFFAFAFA),
    onBackground: Color(0xFF121212),
    surface: Colors.white,
    onSurface: Color(0xFF121212),
  ),
  cardTheme: CardTheme(
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  ),
)
\`\`\`

### Accessibility Guidelines
- Contrast ratio ≥ 4.5:1 for normal text
- Contrast ratio ≥ 3:1 for large text (18pt+)
- Use Color.computeLuminance() to check contrast
`;

    return {
      content: [{ type: 'text', text: scheme }],
    };
  }

  async getResponsiveLayout(args) {
    const { layoutType } = args;

    const layout = `
## Responsive ${layoutType} Layout

\`\`\`dart
class ResponsiveLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Mobile: < 600px
        if (constraints.maxWidth < 600) {
          return MobileLayout();
        }
        // Tablet: 600-1200px
        else if (constraints.maxWidth < 1200) {
          return TabletLayout();
        }
        // Desktop: > 1200px
        else {
          return DesktopLayout();
        }
      },
    );
  }
}

// Use MediaQuery for responsive sizing
final isSmallScreen = MediaQuery.of(context).size.width < 600;
final padding = isSmallScreen ? 16.0 : 24.0;
final columns = isSmallScreen ? 2 : 4;

// Use Flexible/Expanded for adaptive sizing
Row(
  children: [
    Expanded(flex: 2, child: MainContent()),
    if (!isSmallScreen) Expanded(flex: 1, child: Sidebar()),
  ],
)
\`\`\`

### Breakpoints
- Mobile: 0-600dp
- Tablet: 600-1200dp
- Desktop: 1200dp+

### Best Practices
- Use LayoutBuilder for constraint-based layouts
- Test on multiple screen sizes
- Consider orientation changes
- Use percentage-based sizing where appropriate
`;

    return {
      content: [{ type: 'text', text: layout }],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('UI Design MCP server running on stdio');
  }
}

const server = new UIDesignServer();
server.run().catch(console.error);
