# 🚀 Azure Deployment Guide for Mars Rover Mission Control

## Prerequisites ✅
- Azure CLI installed and authenticated
- Node.js and Python installed
- Your project ready for deployment

## Architecture Overview
- **Frontend**: Azure Static Web Apps
- **Backend**: Azure Functions (Python)
- **Storage**: Azure Storage Account
- **Database**: Azure Cosmos DB (optional)

## Step 1: Prepare Your Project

### 1.1 Create Azure Function Backend
```bash
# Create function directory
mkdir azure-backend
cd azure-backend

# Initialize Azure Functions
func init . --python
func new --name mars-rover-api --template "HTTP trigger" --authlevel "anonymous"
```

### 1.2 Create Frontend Build
```bash
cd ../frontend
yarn install
yarn build
```

## Step 2: Deploy Backend (Azure Functions)

### 2.1 Create Function App
```bash
# Set variables
RESOURCE_GROUP="mars-rover-rg"
LOCATION="eastus"
FUNCTION_APP="mars-rover-api-$(date +%s)"
STORAGE_ACCOUNT="marsrover$(date +%s)"

# Create resource group
az group create --name $RESOURCE_GROUP --location $LOCATION

# Create storage account
az storage account create \
  --name $STORAGE_ACCOUNT \
  --resource-group $RESOURCE_GROUP \
  --location $LOCATION \
  --sku Standard_LRS

# Create function app
az functionapp create \
  --resource-group $RESOURCE_GROUP \
  --consumption-plan-location $LOCATION \
  --runtime python \
  --runtime-version 3.9 \
  --functions-version 4 \
  --name $FUNCTION_APP \
  --storage-account $STORAGE_ACCOUNT
```

### 2.2 Deploy Function Code
```bash
# Deploy function
func azure functionapp publish $FUNCTION_APP
```

## Step 3: Deploy Frontend (Azure Static Web Apps)

### 3.1 Create Static Web App
```bash
# Create static web app
az staticwebapp create \
  --name mars-rover-frontend-$(date +%s) \
  --resource-group $RESOURCE_GROUP \
  --location "Central US" \
  --source https://github.com/your-username/mars-rover \
  --branch main \
  --app-location "/frontend" \
  --output-location "build"
```

### 3.2 Manual Deployment (Alternative)
```bash
# Install Static Web Apps CLI
npm install -g @azure/static-web-apps-cli

# Deploy manually
swa deploy ./build --deployment-token YOUR_TOKEN
```

## Step 4: Environment Variables

### 4.1 Function App Settings
```bash
az functionapp config appsettings set \
  --name $FUNCTION_APP \
  --resource-group $RESOURCE_GROUP \
  --settings NASA_API_KEY="your-nasa-api-key"
```

### 4.2 Frontend Environment
- Set `REACT_APP_BACKEND_URL` to your Function App URL

## Step 5: Test Deployment

### 5.1 Test Backend
```bash
# Get function URL
FUNCTION_URL=$(az functionapp show --name $FUNCTION_APP --resource-group $RESOURCE_GROUP --query "hostNames[0]" --output tsv)

# Test API
curl "https://$FUNCTION_URL/api/mars_rover_api?sol=1000"
```

### 5.2 Test Frontend
- Open your Static Web App URL
- Verify all features work correctly

## Cost Estimation
- **Static Web Apps**: $0-9/month (free tier: 100GB bandwidth)
- **Functions**: $0-20/month (1M requests free)
- **Storage**: $1-5/month
- **Total**: $1-34/month

## Troubleshooting

### Common Issues:
1. **Subscription not found**: Try `az login` again
2. **Function deployment fails**: Check Python version compatibility
3. **Static Web App creation fails**: Ensure GitHub repository is public

### Useful Commands:
```bash
# View logs
az functionapp logs tail --name $FUNCTION_APP --resource-group $RESOURCE_GROUP

# List resources
az resource list --resource-group $RESOURCE_GROUP --output table

# Delete everything
az group delete --name $RESOURCE_GROUP --yes
```

## Next Steps
1. Set up custom domain (optional)
2. Configure monitoring and alerts
3. Set up CI/CD pipeline
4. Add database for data persistence
