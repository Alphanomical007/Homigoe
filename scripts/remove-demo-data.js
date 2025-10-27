#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

const filePath = path.join(__dirname, '..', 'apps', 'homigoadmin', 'src', 'services', 'userService.ts');

console.log('🧹 Removing all demo data from userService.ts...\n');

let content = fs.readFileSync(filePath, 'utf8');
let changesCount = 0;

// Remove demo providers array
if (content.includes('const demoProviders:')) {
    console.log('✓ Removing demoProviders array...');
    content = content.replace(/const demoProviders: Provider\[\] = \[[\s\S]*?\];/, '');
    changesCount++;
}

// Remove demo services array
if (content.includes('const demoServices:')) {
    console.log('✓ Removing demoServices array...');
    content = content.replace(/const demoServices: ServiceItem\[\] = \[[\s\S]*?\];/, '');
    changesCount++;
}

// Remove demo bookings array
if (content.includes('const demoBookings:')) {
    console.log('✓ Removing demoBookings array...');
    content = content.replace(/const demoBookings: Booking\[\] = \[[\s\S]*?\];/, '');
    changesCount++;
}

// Remove demo available providers array
if (content.includes('const demoAvailableProviders:')) {
    console.log('✓ Removing demoAvailableProviders array...');
    content = content.replace(/const demoAvailableProviders: AvailableProvider\[\] = \[[\s\S]*?\];/, '');
    changesCount++;
}

// Remove demo disputes array
if (content.includes('const demoDisputes:')) {
    console.log('✓ Removing demoDisputes array...');
    content = content.replace(/const demoDisputes: Dispute\[\] = \[[\s\S]*?\];/, '');
    changesCount++;
}

// Remove apply list options functions (not needed without demo data)
if (content.includes('const applyProviderListOptions =')) {
    console.log('✓ Removing applyProviderListOptions function...');
    content = content.replace(/const applyProviderListOptions = \([\s\S]*?\n\};/, '');
    changesCount++;
}

if (content.includes('const applyServiceListOptions =')) {
    console.log('✓ Removing applyServiceListOptions function...');
    content = content.replace(/const applyServiceListOptions = \([\s\S]*?\n\};/, '');
    changesCount++;
}

if (content.includes('const applyDisputeListOptions =')) {
    console.log('✓ Removing applyDisputeListOptions function...');
    content = content.replace(/const applyDisputeListOptions = \([\s\S]*?\n\};/, '');
    changesCount++;
}

// Remove updateDemoProviderStatus function
if (content.includes('const updateDemoProviderStatus =')) {
    console.log('✓ Removing updateDemoProviderStatus function...');
    content = content.replace(/const updateDemoProviderStatus = \([\s\S]*?\n\};/, '');
    changesCount++;
}

// Replace demo mode checks with error throws
console.log('\n📝 Replacing demo mode fallbacks with errors...\n');

// In getProviders
content = content.replace(
    /async getProviders\(options: PaginationOptions = \{\}\): Promise<PaginatedResult<Provider>> \{[\s]*if \(checkDemoMode\(\)\) \{[\s\S]*?return applyProviderListOptions\(demoProviders, options\);[\s]*\}/,
    `async getProviders(options: PaginationOptions = {}): Promise<PaginatedResult<Provider>> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }`
);

// Replace demo fallbacks in catch blocks
content = content.replace(/return applyProviderListOptions\(demoProviders, options\);/g,
    'throw error;');

content = content.replace(/return applyServiceListOptions\(demoServices, options\);/g,
    'throw error;');

content = content.replace(/return applyDisputeListOptions\(demoDisputes, options\);/g,
    'throw error;');

// Replace demo bookings returns
content = content.replace(/return demoBookings;/g,
    'throw new Error(\'Demo mode is not supported. Please configure Firebase.\');');

content = content.replace(/callback\(demoBookings\);/g,
    'throw new Error(\'Demo mode is not supported. Please configure Firebase.\');');

content = content.replace(/callback\(\[\.\.\. demoBookings\]\);/g,
    'throw new Error(\'Demo mode is not supported. Please configure Firebase.\');');

// Replace demo available providers
content = content.replace(/return demoAvailableProviders\.filter\([\s\S]*?\);/g,
    'throw new Error(\'Demo mode is not supported. Please configure Firebase.\');');

// Clean up multiple empty lines
content = content.replace(/\n{3,}/g, '\n\n');

// Save the file
fs.writeFileSync(filePath, content, 'utf8');

console.log(`✅ Successfully removed all demo data!`);
console.log(`   Total changes: ${changesCount}`);
console.log(`\n📁 File updated: ${filePath}`);