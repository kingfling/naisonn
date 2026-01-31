#!/bin/bash

# Exit on error
set -e

# Function to print colored output
print_message() {
    echo -e "\033[1;32m$1\033[0m"
}

# Function to handle errors
handle_error() {
    print_message "Error: $1"
    exit 1
}


# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    handle_error "Please run this script as root (sudo ./start-script.sh)"
fi

# Update package lists
print_message "Updating package lists..."
apt-get update || handle_error "Failed to update package lists"

# Install Docker
print_message "Installing Docker..."
apt-get install -y docker.io || handle_error "Failed to install Docker"

# Install Docker
print_message "Installing rlwrap for start-script..."
apt-get install -y rlwrap || handle_error "Failed to install rlwrap"


# Enable and start Docker service
print_message "Enabling and starting Docker service..."
systemctl enable docker || handle_error "Failed to enable Docker service"
systemctl start docker || handle_error "Failed to start Docker service"

# Add current user to docker group
print_message "Adding current user to docker group..."
usermod -aG docker $SUDO_USER || handle_error "Failed to add user to docker group"

# Note: Group membership will take effect after reboot
print_message "User added to docker group. Group membership will be active after reboot."

# Download and setup practice shell
print_message "Downloading practice shell from S3..."
curl -L -o /usr/local/bin/training_shell https://alx-12week-cyber-free-download-scripts.s3.amazonaws.com/training-shell-enhanced.sh || handle_error "Failed to download practice shell"

# Make the practice shell executable
chmod +x /usr/local/bin/training_shell || handle_error "Failed to make practice shell executable"

# Download and setup practice shell completion
print_message "Downloading practice shell completion from S3..."
curl -L -o /usr/local/bin/training_shell_completion https://alx-12week-cyber-free-download-scripts.s3.amazonaws.com/training_shell_completion.txt || handle_error "Failed to download practice shell completion"




# Create rlwrap wrapper script for the practice shell
print_message "Creating rlwrap wrapper for practice shell..."
cat > /usr/local/bin/prac_shell_wrapper << 'EOF'
#!/bin/bash

# Give the terminal emulator time to set up properly
sleep 0.1

exec rlwrap --no-warnings -f /usr/local/bin/training_shell_completion /usr/local/bin/training_shell "$@"
EOF

# Make the wrapper executable
chmod +x /usr/local/bin/prac_shell_wrapper || handle_error "Failed to make wrapper executable"

# Add wrapper to /etc/shells
print_message "Adding practice shell wrapper to available shells..."
echo "/usr/local/bin/prac_shell_wrapper" >> /etc/shells || handle_error "Failed to add practice shell wrapper to /etc/shells"

# Set practice shell wrapper as default for the current user only
print_message "Setting practice shell wrapper as default for current user..."
chsh -s /usr/local/bin/prac_shell_wrapper $SUDO_USER || handle_error "Failed to set practical shell wrapper for user $SUDO_USER"

print_message "The practical shell has been installed and set as the default shell."
print_message "Rebooting in 5 seconds to apply all changes..."
sleep 5
reboot 