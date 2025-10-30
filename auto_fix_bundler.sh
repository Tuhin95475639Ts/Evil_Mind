#!/bin/bash

# Automated Bundler Fix Script
# This script attempts multiple solutions to fix bundler gem installation issues

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Bundler Gem Installation Fix ===${NC}\n"

# Function to check if command succeeded
check_success() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ $1${NC}"
        return 0
    else
        echo -e "${RED}✗ $1${NC}"
        return 1
    fi
}

# Check if we're running as root
if [ "$EUID" -eq 0 ]; then 
    echo -e "${YELLOW}WARNING: Running as root is not recommended for bundler${NC}"
    echo "Consider running this script as a regular user"
    echo ""
fi

# Find Gemfile location
if [ ! -f "Gemfile" ]; then
    echo -e "${YELLOW}Gemfile not found in current directory${NC}"
    echo "Please run this script from the directory containing your Gemfile"
    echo "Or specify the path: $0 /path/to/project"
    
    if [ -n "$1" ]; then
        cd "$1" || exit 1
        echo "Changed to directory: $(pwd)"
    else
        exit 1
    fi
fi

echo "Working directory: $(pwd)"
echo ""

# Step 1: Backup Gemfile.lock
echo -e "${YELLOW}Step 1: Backing up Gemfile.lock...${NC}"
if [ -f "Gemfile.lock" ]; then
    cp Gemfile.lock "Gemfile.lock.backup.$(date +%Y%m%d_%H%M%S)"
    check_success "Gemfile.lock backed up"
else
    echo "No Gemfile.lock found (this is okay)"
fi
echo ""

# Step 2: Clean bundler cache
echo -e "${YELLOW}Step 2: Cleaning bundler cache...${NC}"
bundle clean --force 2>/dev/null || true
rm -rf .bundle/cache
check_success "Cache cleaned"
echo ""

# Step 3: Remove vendor/bundle
echo -e "${YELLOW}Step 3: Removing vendor/bundle...${NC}"
if [ -d "vendor/bundle" ]; then
    rm -rf vendor/bundle
    check_success "vendor/bundle removed"
else
    echo "No vendor/bundle directory found"
fi
echo ""

# Step 4: Configure bundler
echo -e "${YELLOW}Step 4: Configuring bundler...${NC}"
bundle config set --local path 'vendor/bundle'
bundle config set --local retry 5
bundle config set --local jobs 4
bundle config set --local force_ruby_platform true
check_success "Bundler configured"
echo ""

# Step 5: Update RubyGems
echo -e "${YELLOW}Step 5: Updating RubyGems...${NC}"
gem update --system --no-document 2>/dev/null || echo "Could not update RubyGems (may need elevated privileges)"
echo ""

# Step 6: Update bundler
echo -e "${YELLOW}Step 6: Updating bundler...${NC}"
gem install bundler --no-document 2>/dev/null || echo "Could not update bundler (may need elevated privileges)"
echo ""

# Step 7: Install problematic gems individually
echo -e "${YELLOW}Step 7: Installing problematic gems...${NC}"
echo "Installing racc..."
gem install racc -v 1.8.1 --no-document 2>/dev/null || bundle update racc 2>/dev/null || echo "Will try via bundle install"

echo "Installing domain_name..."
gem install domain_name -v 0.6.20240107 --no-document 2>/dev/null || bundle update domain_name 2>/dev/null || echo "Will try via bundle install"
echo ""

# Step 8: Remove Gemfile.lock and regenerate
echo -e "${YELLOW}Step 8: Regenerating Gemfile.lock...${NC}"
if [ -f "Gemfile.lock" ]; then
    rm Gemfile.lock
    check_success "Gemfile.lock removed"
fi
echo ""

# Step 9: Run bundle install
echo -e "${YELLOW}Step 9: Running bundle install...${NC}"
if bundle install --retry=5 --jobs=4; then
    echo -e "${GREEN}✓ Bundle install successful!${NC}"
    echo ""
    echo -e "${GREEN}=== FIX COMPLETED SUCCESSFULLY ===${NC}"
    exit 0
else
    echo -e "${RED}✗ Bundle install failed${NC}"
    echo ""
    
    # Try alternative approach
    echo -e "${YELLOW}Trying alternative approach...${NC}"
    
    # Update specific gems
    bundle update racc domain_name nokogiri http-cookie 2>/dev/null || true
    
    # Try install again
    if bundle install --no-deployment --retry=5; then
        echo -e "${GREEN}✓ Bundle install successful with alternative approach!${NC}"
        echo ""
        echo -e "${GREEN}=== FIX COMPLETED SUCCESSFULLY ===${NC}"
        exit 0
    else
        echo -e "${RED}=== FIX FAILED ===${NC}"
        echo ""
        echo "Manual intervention required. Please try:"
        echo "1. Check Ruby version: ruby --version"
        echo "2. Check gem sources: gem sources -l"
        echo "3. Try: gem install racc domain_name"
        echo "4. Check network connectivity to rubygems.org"
        echo "5. Review BUNDLER_FIX_GUIDE.md for more solutions"
        exit 1
    fi
fi
