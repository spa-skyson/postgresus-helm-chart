#!/bin/bash

# Quickstart script for Postgresus Helm deployment

set -e

CHART_PATH="./helm-chart/postgresus"
RELEASE_NAME="postgresus"
NAMESPACE="postgresus"

echo "==================================="
echo "Postgresus Helm Chart - Quick Start"
echo "==================================="
echo ""

# Function to display menu
show_menu() {
    echo "Please select an action:"
    echo "1) Install (default values)"
    echo "2) Install (with custom values file)"
    echo "3) Upgrade existing release"
    echo "4) Dry-run (test without installing)"
    echo "5) Show rendered templates"
    echo "6) Uninstall"
    echo "7) Check status"
    echo "8) Show logs"
    echo "9) Lint chart"
    echo "0) Exit"
    echo ""
}

# Main menu loop
while true; do
    show_menu
    read -p "Enter your choice [0-9]: " choice

    case $choice in
        1)
            echo "Installing Postgresus with default values..."
            helm install $RELEASE_NAME $CHART_PATH -n $NAMESPACE --create-namespace
            echo "Installation complete!"
            kubectl get all -n $NAMESPACE
            ;;
        2)
            read -p "Enter path to custom values file: " values_file
            if [ -f "$values_file" ]; then
                echo "Installing Postgresus with custom values from $values_file..."
                helm install $RELEASE_NAME $CHART_PATH -n $NAMESPACE --create-namespace -f "$values_file"
                echo "Installation complete!"
                kubectl get all -n $NAMESPACE
            else
                echo "Error: File $values_file not found!"
            fi
            ;;
        3)
            echo "Upgrading Postgresus release..."
            read -p "Use custom values file? (y/n): " use_custom
            if [ "$use_custom" = "y" ]; then
                read -p "Enter path to custom values file: " values_file
                if [ -f "$values_file" ]; then
                    helm upgrade $RELEASE_NAME $CHART_PATH -n $NAMESPACE -f "$values_file"
                else
                    echo "Error: File $values_file not found!"
                    continue
                fi
            else
                helm upgrade $RELEASE_NAME $CHART_PATH -n $NAMESPACE
            fi
            echo "Upgrade complete!"
            kubectl get all -n $NAMESPACE
            ;;
        4)
            echo "Performing dry-run installation..."
            helm install $RELEASE_NAME $CHART_PATH -n $NAMESPACE --dry-run --debug
            ;;
        5)
            echo "Rendering templates..."
            helm template $RELEASE_NAME $CHART_PATH -n $NAMESPACE
            ;;
        6)
            read -p "Are you sure you want to uninstall Postgresus? (yes/no): " confirm
            if [ "$confirm" = "yes" ]; then
                echo "Uninstalling Postgresus..."
                helm uninstall $RELEASE_NAME -n $NAMESPACE
                echo "Uninstallation complete!"
                read -p "Delete namespace $NAMESPACE? (y/n): " delete_ns
                if [ "$delete_ns" = "y" ]; then
                    kubectl delete namespace $NAMESPACE
                    echo "Namespace deleted!"
                fi
            else
                echo "Uninstall cancelled."
            fi
            ;;
        7)
            echo "=== Helm Release Status ==="
            helm status $RELEASE_NAME -n $NAMESPACE
            echo ""
            echo "=== Pods ==="
            kubectl get pods -n $NAMESPACE
            echo ""
            echo "=== Services ==="
            kubectl get svc -n $NAMESPACE
            echo ""
            echo "=== Ingress ==="
            kubectl get ingress -n $NAMESPACE
            echo ""
            echo "=== PVC ==="
            kubectl get pvc -n $NAMESPACE
            ;;
        8)
            echo "Fetching logs..."
            kubectl logs -n $NAMESPACE -l app=postgresus --tail=100 -f
            ;;
        9)
            echo "Linting chart..."
            helm lint $CHART_PATH
            ;;
        0)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo "Invalid choice! Please try again."
            ;;
    esac

    echo ""
    read -p "Press Enter to continue..."
    echo ""
done
