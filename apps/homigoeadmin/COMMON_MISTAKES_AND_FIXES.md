
### 12.  MISSING DEPENDENCIES AFTER BRANCH SWITCH

**The Problem:**
Next.js build failed with \Module not found: Can't resolve 'lenis'\ even though it was listed in \package.json\.

**Root Cause:**
Dependencies were not installed or \
ode_modules\ was out of sync with \package.json\.

**The Fix:**
Run \
pm install\ to ensure all dependencies are present before building.

\\\ash
cd apps/homigoeadmin
npm install
npm run build
\\\

