#!/bin/bash

# Fix Bundler gem installation issues
# This script addresses the missing gem errors and bundler configuration

echo "[INFO] Fixing Bundler gem installation issues..."

# Clean bundler cache to force fresh downloads
echo "[INFO] Cleaning Bundler cache..."
bundle clean --force 2>/dev/null || true

# Remove Gemfile.lock to regenerate dependencies
if [ -f "Gemfile.lock" ]; then
    echo "[INFO] Backing up and removing Gemfile.lock..."
    cp Gemfile.lock Gemfile.lock.backup
    rm Gemfile.lock
fi

# Configure bundler to not use system gems and set proper path
echo "[INFO] Configuring Bundler..."
bundle config set --local path 'vendor/bundle'
bundle config set --local without 'development:test'
bundle config set --local jobs 4
bundle config set --local retry 3

# Update RubyGems to latest version
echo "[INFO] Updating RubyGems..."
gem update --system --no-document 2>/dev/null || echo "[WARN] Could not update RubyGems (may need sudo)"

# Install specific problematic gems first
echo "[INFO] Installing problematic gems individually..."
gem install racc -v 1.8.1 --no-document 2>/dev/null || echo "[WARN] Could not install racc directly"
gem install domain_name -v 0.6.20240107 --no-document 2>/dev/null || echo "[WARN] Could not install domain_name directly"

# Try to install with bundler
echo "[INFO] Running bundle install..."
bundle install --retry=3 --jobs=4

if [ $? -eq 0 ]; then
    echo "[SUCCESS] Bundle install completed successfully!"
else
    echo "[ERROR] Bundle install failed. Trying alternative approach..."
    
    # Alternative: Install without deployment mode
    bundle install --no-deployment --retry=3
    
    if [ $? -eq 0 ]; then
        echo "[SUCCESS] Bundle install completed with alternative approach!"
    else
        echo "[ERROR] Bundle install still failing. Manual intervention required."
        echo ""
        echo "Suggested manual steps:"
        echo "1. Check your Ruby version: ruby --version"
        echo "2. Update bundler: gem install bundler"
        echo "3. Clear gem cache: rm -rf vendor/bundle .bundle"
        echo "4. Try: bundle update racc domain_name"
        echo "5. Then: bundle install"
        exit 1
    fi
fi

echo "[INFO] Fix script completed!"
