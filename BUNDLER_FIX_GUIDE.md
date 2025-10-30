# Bundler Gem Installation Fix Guide

## Problem Summary
The installation is failing because:
1. **Missing gems**: `racc-1.8.1.gem` and `domain_name-0.6.20240107.gem` cannot be found
2. **Running as root**: Bundler warns against running as root user
3. **Gem cache issues**: Local gem specifications differ from remote

## Solutions

### Solution 1: Quick Fix (Recommended)
```bash
# Navigate to the directory with Gemfile
cd /path/to/your/project

# Clear bundler cache and config
rm -rf .bundle vendor/bundle
rm Gemfile.lock

# Configure bundler for local installation
bundle config set --local path 'vendor/bundle'

# Update bundler itself
gem install bundler

# Install gems with retry
bundle install --retry=3
```

### Solution 2: Fix Specific Gems
```bash
# Install the problematic gems from source
gem install racc -v 1.8.1
gem install domain_name -v 0.6.20240107

# Then run bundle install
bundle install
```

### Solution 3: Update Gemfile Dependencies
If the above doesn't work, update your Gemfile to use newer versions:

```ruby
# In your Gemfile, update these gems:
gem 'nokogiri', '~> 1.18'  # Uses latest racc
gem 'http-cookie', '~> 1.1'  # Uses latest domain_name
```

Then run:
```bash
bundle update nokogiri http-cookie
bundle install
```

### Solution 4: Non-Root User Installation
If running as root is the issue:

```bash
# Create a non-root user (if needed)
useradd -m bundleuser
su - bundleuser

# Then run bundle install as that user
cd /path/to/project
bundle install
```

### Solution 5: Clear All Gem Caches
```bash
# Clear system gem cache
gem cleanup

# Clear bundler cache
bundle clean --force

# Remove vendor directory
rm -rf vendor/bundle

# Reinstall
bundle install
```

## Fix the install Script Issue

The error `./install: line 196: RUBY_VERSION: command not found` suggests the install script has a bug.

If you have access to the install script, find line 196 and change:
```bash
# Wrong:
RUBY_VERSION

# Correct:
$RUBY_VERSION
# or
$(ruby --version)
# or
ruby -v
```

## Prevention

To avoid these issues in the future:

1. **Don't run as root**: Always use a regular user account
2. **Keep gems updated**: Regularly run `bundle update`
3. **Use specific versions**: Pin gem versions in Gemfile.lock
4. **Clear cache periodically**: Run `bundle clean` to remove old gems

## Debugging Commands

```bash
# Check Ruby version
ruby --version

# Check bundler version
bundle --version

# Check gem environment
gem env

# List installed gems
gem list

# Check bundler config
bundle config list

# Verbose bundle install
bundle install --verbose
```

## If All Else Fails

1. Remove Ruby and reinstall:
```bash
# Using rbenv
rbenv uninstall <version>
rbenv install <version>

# Or using rvm
rvm remove <version>
rvm install <version>
```

2. Start fresh:
```bash
rm -rf ~/.bundle
rm -rf vendor/bundle
rm Gemfile.lock
bundle install
```
