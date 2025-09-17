#!/bin/bash

# Mars Rover Mission Control - Step-by-Step Azure Deployment
# This script guides you through deploying to Azure

set -e

# Configuration
RESOURCE_GROUP="mars-rover-rg"
LOCATION="eastus"
FUNCTION_APP="mars-rover-api-$(date +%s)"
STORAGE_ACCOUNT="marsrover$(date +%s)"
STATIC_WEB_APP="mars-rover-frontend-$(date +%s)"

echo "🚀 Mars Rover Mission Control - Azure Deployment"
echo "================================================"
echo ""

# Check prerequisites
echo "📋 Checking prerequisites..."

if ! command -v az &> /dev/null; then
    echo "❌ Azure CLI not found. Please install it first:"
    echo "   brew install azure-cli"
    exit 1
fi

if ! command -v func &> /dev/null; then
    echo "❌ Azure Functions Core Tools not found. Installing..."
    npm install -g azure-functions-core-tools@4 --unsafe-perm true
fi

if ! command -v swa &> /dev/null; then
    echo "❌ Static Web Apps CLI not found. Installing..."
    npm install -g @azure/static-web-apps-cli
fi

echo "✅ Prerequisites check complete"
echo ""

# Step 1: Authentication
echo "🔐 Step 1: Azure Authentication"
echo "-------------------------------"
if ! az account show &> /dev/null; then
    echo "Please login to Azure:"
    az login
fi

SUBSCRIPTION_ID=$(az account show --query id --output tsv)
echo "✅ Authenticated with subscription: $SUBSCRIPTION_ID"
echo ""

# Step 2: Create Resource Group
echo "📁 Step 2: Creating Resource Group"
echo "----------------------------------"
az group create --name $RESOURCE_GROUP --location $LOCATION
echo "✅ Resource group created: $RESOURCE_GROUP"
echo ""

# Step 3: Create Storage Account
echo "🪣 Step 3: Creating Storage Account"
echo "-----------------------------------"
az storage account create \
  --name $STORAGE_ACCOUNT \
  --resource-group $RESOURCE_GROUP \
  --location $LOCATION \
  --sku Standard_LRS \
  --kind StorageV2
echo "✅ Storage account created: $STORAGE_ACCOUNT"
echo ""

# Step 4: Deploy Backend (Azure Functions)
echo "⚡ Step 4: Deploying Backend (Azure Functions)"
echo "----------------------------------------------"

# Create function app
az functionapp create \
  --resource-group $RESOURCE_GROUP \
  --consumption-plan-location $LOCATION \
  --runtime python \
  --runtime-version 3.9 \
  --functions-version 4 \
  --name $FUNCTION_APP \
  --storage-account $STORAGE_ACCOUNT

echo "✅ Function app created: $FUNCTION_APP"

# Deploy function code
cd azure-backend
func azure functionapp publish $FUNCTION_APP --python

# Get function URL
FUNCTION_URL="https://$FUNCTION_APP.azurewebsites.net/api/mars_rover_api"
echo "✅ Backend deployed at: $FUNCTION_URL"

cd ..
echo ""

# Step 5: Build Frontend
echo "📦 Step 5: Building Frontend"
echo "----------------------------"
cd frontend

# Create production environment file
echo "REACT_APP_BACKEND_URL=$FUNCTION_URL" > .env.production

yarn install
yarn build

echo "✅ Frontend built successfully"
cd ..
echo ""

# Step 6: Deploy Frontend (Azure Static Web Apps)
echo "🌐 Step 6: Deploying Frontend (Azure Static Web Apps)"
echo "-----------------------------------------------------"

# Create static web app
az staticwebapp create \
  --name $STATIC_WEB_APP \
  --resource-group $RESOURCE_GROUP \
  --location "Central US" \
  --source https://github.com/your-username/mars-rover \
  --branch main \
  --app-location "/frontend" \
  --output-location "build"

echo "✅ Static web app created: $STATIC_WEB_APP"

# Get deployment token
DEPLOYMENT_TOKEN=$(az staticwebapp secrets list --name $STATIC_WEB_APP --resource-group $RESOURCE_GROUP --query "properties.apiKey" --output tsv)

if [ -z "$DEPLOYMENT_TOKEN" ]; then
    echo "⚠️  Could not get deployment token. You may need to deploy manually."
    echo "   Go to Azure Portal > Static Web Apps > $STATIC_WEB_APP > Deploy"
else
    # Deploy to Static Web Apps
    cd frontend
    swa deploy ./build --deployment-token $DEPLOYMENT_TOKEN
    cd ..
    echo "✅ Frontend deployed successfully"
fi

# Get hosting URL
HOSTING_URL=$(az staticwebapp show --name $STATIC_WEB_APP --resource-group $RESOURCE_GROUP --query "defaultHostname" --output tsv)
echo "✅ Frontend URL: https://$HOSTING_URL"
echo ""

# Step 7: Test Deployment
echo "🧪 Step 7: Testing Deployment"
echo "-----------------------------"

# Test backend
echo "Testing backend API..."
BACKEND_RESPONSE=$(curl -s "$FUNCTION_URL?sol=1000" | head -c 100)
if [[ $BACKEND_RESPONSE == *"currentSol"* ]]; then
    echo "✅ Backend API working correctly"
else
    echo "❌ Backend API test failed"
fi

echo ""

# Final Summary
echo "🎉 Deployment Complete!"
echo "======================="
echo ""
echo "📊 Deployment Summary:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Storage Account: $STORAGE_ACCOUNT"
echo "  Function App: $FUNCTION_APP"
echo "  Static Web App: $STATIC_WEB_APP"
echo "  Backend URL: $FUNCTION_URL"
echo "  Frontend URL: https://$HOSTING_URL"
echo ""
echo "🔧 Next Steps:"
echo "  1. Test your application at: https://$HOSTING_URL"
echo "  2. Monitor logs: az functionapp logs tail --name $FUNCTION_APP --resource-group $RESOURCE_GROUP"
echo "  3. Set up custom domain (optional)"
echo "  4. Configure monitoring and alerts"
echo ""
echo "💰 Estimated monthly cost: $1-34 (depending on usage)"
echo ""
echo "🔍 Useful Commands:"
echo "  View logs: az functionapp logs tail --name $FUNCTION_APP --resource-group $RESOURCE_GROUP"
echo "  Update function: func azure functionapp publish $FUNCTION_APP"
echo "  Delete resources: az group delete --name $RESOURCE_GROUP --yes"
echo ""
echo "📚 Documentation:"
echo "  Azure Functions: https://docs.microsoft.com/en-us/azure/azure-functions/"
echo "  Static Web Apps: https://docs.microsoft.com/en-us/azure/static-web-apps/"
