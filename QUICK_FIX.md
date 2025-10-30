# Quick Fix for Bundler Gem Installation Errors

## The Problem
You're seeing these errors:
- `Could not find racc-1.8.1.gem for installation`
- `Could not find domain_name-0.6.20240107.gem for installation`
- `Don't run Bundler as root`

## Quick Solution

### Option 1: Run the Automated Fix Script (Easiest)
```bash
# Navigate to your project directory (where Gemfile is located)
cd /path/to/your/project

# Run the automated fix script
/vercel/sandbox/auto_fix_bundler.sh
```

### Option 2: Manual Quick Fix
```bash
# Navigate to your project directory
cd /path/to/your/project

# Clean everything
rm -rf .bundle vendor/bundle Gemfile.lock

# Configure bundler
bundle config set --local path 'vendor/bundle'
bundle config set --local retry 5

# Install
bundle install
```

### Option 3: Install Missing Gems First
```bash
# Install the specific missing gems
gem install racc -v 1.8.1
gem install domain_name -v 0.6.20240107

# Then run bundle install
bundle install
```

## If You're Running as Root

**Don't run as root!** But if you must:

```bash
# Set bundler to install in project directory
bundle config set --local path 'vendor/bundle'
bundle config set --local disable_shared_gems true

# Then install
bundle install
```

## Still Not Working?

1. **Check your Ruby version:**
   ```bash
   ruby --version
   ```

2. **Update bundler:**
   ```bash
   gem install bundler
   ```

3. **Check gem sources:**
   ```bash
   gem sources -l
   ```
   Should show: https://rubygems.org/

4. **Clear all caches:**
   ```bash
   gem cleanup
   rm -rf ~/.bundle
   bundle install
   ```

## Need More Help?

See `BUNDLER_FIX_GUIDE.md` for comprehensive solutions and debugging steps.
