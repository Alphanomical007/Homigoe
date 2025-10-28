#!/usr/bin/env node

/**
 * MCP Server Health Monitor
 * Continuously monitors and optimizes MCP server performance
 */

const http = require('http');
const { exec } = require('child_process');
const fs = require('fs').promises;
const path = require('path');

class MCPHealthMonitor {
  constructor() {
    this.config = {
      checkInterval: 5000, // 5 seconds
      restartAttempts: 3,
      emulatorPorts: {
        firestore: 8080,
        auth: 9099,
        storage: 9199,
        ui: 4000,
      },
      mcpServers: [
        { name: 'workspace-manager', file: 'workspace-server.js', critical: true },
        { name: 'firebase-homigo', file: 'firebase-server.js', critical: true, requiresEmulator: true },
        { name: 'flutter-ui', file: 'flutter-ui-server.js', critical: false },
        { name: 'razorpay-helper', file: 'razorpay-server.js', critical: false },
      ],
    };
    
    this.status = {
      emulators: {},
      servers: {},
      lastCheck: null,
    };
  }

  async checkPort(port) {
    return new Promise((resolve) => {
      const req = http.request({
        host: '127.0.0.1',
        port,
        method: 'HEAD',
        timeout: 2000,
      }, () => {
        resolve(true);
      });
      
      req.on('error', () => resolve(false));
      req.on('timeout', () => {
        req.destroy();
        resolve(false);
      });
      
      req.end();
    });
  }

  async checkEmulators() {
    const results = {};
    
    for (const [name, port] of Object.entries(this.config.emulatorPorts)) {
      const isUp = await this.checkPort(port);
      results[name] = {
        port,
        status: isUp ? 'running' : 'down',
        url: `http://127.0.0.1:${port}`,
      };
    }
    
    this.status.emulators = results;
    return results;
  }

  async checkMCPServer(server) {
    try {
      const filePath = path.join(__dirname, server.file);
      await fs.access(filePath);
      
      // Check if it requires emulator and emulator is running
      if (server.requiresEmulator) {
        const firestoreStatus = this.status.emulators.firestore?.status;
        if (firestoreStatus !== 'running') {
          return {
            status: 'waiting',
            reason: 'Waiting for Firebase emulator',
          };
        }
      }
      
      return {
        status: 'ready',
        file: server.file,
      };
    } catch (error) {
      return {
        status: 'error',
        error: error.message,
      };
    }
  }

  async checkAllServers() {
    const results = {};
    
    for (const server of this.config.mcpServers) {
      results[server.name] = await this.checkMCPServer(server);
    }
    
    this.status.servers = results;
    return results;
  }

  async generateReport() {
    await this.checkEmulators();
    await this.checkAllServers();
    
    this.status.lastCheck = new Date().toISOString();
    
    const report = {
      timestamp: this.status.lastCheck,
      health: 'healthy',
      emulators: this.status.emulators,
      servers: this.status.servers,
      recommendations: [],
    };
    
    // Check for issues
    const emulatorsDown = Object.values(this.status.emulators).filter(e => e.status === 'down');
    if (emulatorsDown.length > 0) {
      report.health = 'degraded';
      report.recommendations.push({
        severity: 'high',
        message: `${emulatorsDown.length} Firebase emulator(s) down`,
        action: 'Run: npx firebase emulators:start --project demo-homigo',
      });
    }
    
    const serversWithIssues = Object.entries(this.status.servers)
      .filter(([name, status]) => status.status === 'error' || status.status === 'waiting');
    
    if (serversWithIssues.length > 0) {
      report.health = 'degraded';
      serversWithIssues.forEach(([name, status]) => {
        report.recommendations.push({
          severity: 'medium',
          message: `MCP server "${name}" is ${status.status}`,
          action: status.reason || 'Check server configuration',
        });
      });
    }
    
    return report;
  }

  async startMonitoring() {
    console.log('🏥 MCP Health Monitor started');
    console.log('━'.repeat(60));
    
    const monitor = async () => {
      const report = await this.generateReport();
      
      // Clear console (optional)
      // console.clear();
      
      console.log(`\n⏰ Health Check: ${new Date().toLocaleTimeString()}`);
      console.log('━'.repeat(60));
      
      // Emulators status
      console.log('\n🔥 Firebase Emulators:');
      for (const [name, status] of Object.entries(report.emulators)) {
        const icon = status.status === 'running' ? '✅' : '❌';
        console.log(`  ${icon} ${name.padEnd(12)} : ${status.status.padEnd(10)} (${status.url})`);
      }
      
      // Servers status
      console.log('\n🛠️  MCP Servers:');
      for (const [name, status] of Object.entries(report.servers)) {
        const icon = status.status === 'ready' ? '✅' : status.status === 'waiting' ? '⏳' : '❌';
        const displayStatus = status.reason || status.status;
        console.log(`  ${icon} ${name.padEnd(20)} : ${displayStatus}`);
      }
      
      // Overall health
      console.log(`\n💚 System Health: ${report.health.toUpperCase()}`);
      
      // Recommendations
      if (report.recommendations.length > 0) {
        console.log('\n💡 Recommendations:');
        report.recommendations.forEach((rec, i) => {
          console.log(`  ${i + 1}. [${rec.severity.toUpperCase()}] ${rec.message}`);
          console.log(`     → ${rec.action}`);
        });
      } else {
        console.log('\n✨ All systems optimal!');
      }
      
      console.log('\n' + '━'.repeat(60));
      console.log('Press Ctrl+C to stop monitoring\n');
    };
    
    // Initial check
    await monitor();
    
    // Periodic checks
    this.monitorInterval = setInterval(monitor, this.config.checkInterval);
  }

  async stop() {
    if (this.monitorInterval) {
      clearInterval(this.monitorInterval);
    }
    console.log('\n👋 Health monitor stopped');
  }
}

// Run if called directly
if (require.main === module) {
  const monitor = new MCPHealthMonitor();
  
  process.on('SIGINT', async () => {
    await monitor.stop();
    process.exit(0);
  });
  
  monitor.startMonitoring().catch(console.error);
}

module.exports = MCPHealthMonitor;
