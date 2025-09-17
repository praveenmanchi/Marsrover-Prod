# 🚀 Manual Azure Deployment Guide

## Option 1: Automated Deployment (Recommended)
```bash
./deploy-azure-step-by-step.sh
```

## Option 2: Manual Step-by-Step Deployment

### Step 1: Prepare Azure Environment

1. **Login to Azure Portal**
   - Go to [portal.azure.com](https://portal.azure.com)
   - Sign in with your Azure account

2. **Create Resource Group**
   ```bash
   az group create --name mars-rover-rg --location eastus
   ```

### Step 2: Deploy Backend (Azure Functions)

1. **Create Function App**
   - Go to Azure Portal > Create a resource > Function App
   - Resource Group: `mars-rover-rg`
   - Function App name: `mars-rover-api-YYYYMMDD`
   - Runtime: Python 3.9
   - Region: East US

2. **Deploy Function Code**
   ```bash
   cd azure-backend
   func azure functionapp publish mars-rover-api-YYYYMMDD
   ```

3. **Set Environment Variables**
   - Go to Function App > Configuration > Application settings
   - Add: `NASA_API_KEY` = `9JjogYWIPOUHJKl7RMUmM0pUuepH6wiafS8zgs0d`

4. **Test Backend**
   ```bash
   curl "https://mars-rover-api-YYYYMMDD.azurewebsites.net/api/mars_rover_api?sol=1000"
   ```

### Step 3: Deploy Frontend (Azure Static Web Apps)

1. **Create Static Web App**
   - Go to Azure Portal > Create a resource > Static Web App
   - Resource Group: `mars-rover-rg`
   - Name: `mars-rover-frontend-YYYYMMDD`
   - Region: Central US

2. **Deploy Frontend Code**
   ```bash
   cd frontend
   echo "REACT_APP_BACKEND_URL=https://mars-rover-api-YYYYMMDD.azurewebsites.net/api/mars_rover_api" > .env.production
   yarn build
   
   # Install Static Web Apps CLI
   npm install -g @azure/static-web-apps-cli
   
   # Deploy (you'll need the deployment token from Azure Portal)
   swa deploy ./build --deployment-token YOUR_DEPLOYMENT_TOKEN
   ```

### Step 4: Test Complete Application

1. **Get Frontend URL**
   - Go to Static Web App > Overview
   - Copy the URL

2. **Test Application**
   - Open the URL in your browser
   - Verify all features work correctly

## Troubleshooting

### Common Issues:

1. **"Subscription not found"**
   ```bash
   az login
   az account set --subscription "Your Subscription Name"
   ```

2. **Function deployment fails**
   - Check Python version compatibility
   - Ensure all dependencies are in requirements.txt

3. **Static Web App creation fails**
   - Ensure you have a GitHub repository
   - Make sure the repository is public

4. **CORS issues**
   - Check that the backend URL is correct in frontend environment variables
   - Verify CORS headers in the function code

### Useful Commands:

```bash
# Check Azure resources
az resource list --resource-group mars-rover-rg --output table

# View function logs
az functionapp logs tail --name mars-rover-api-YYYYMMDD --resource-group mars-rover-rg

# Delete all resources
az group delete --name mars-rover-rg --yes
```

## Cost Optimization

- **Free Tier**: Static Web Apps (100GB bandwidth/month)
- **Consumption Plan**: Functions (1M requests/month free)
- **Storage**: Standard LRS (cheapest option)

**Estimated Monthly Cost: $1-34**

## Next Steps After Deployment

1. **Set up Custom Domain** (optional)
2. **Configure Monitoring** (Application Insights)
3. **Set up CI/CD Pipeline** (GitHub Actions)
4. **Add Database** (Azure Cosmos DB for data persistence)
5. **Configure Alerts** (for monitoring)

## Support

- **Azure Documentation**: [docs.microsoft.com/azure](https://docs.microsoft.com/en-us/azure/)
- **Function Apps**: [docs.microsoft.com/azure/azure-functions](https://docs.microsoft.com/en-us/azure/azure-functions/)
- **Static Web Apps**: [docs.microsoft.com/azure/static-web-apps](https://docs.microsoft.com/en-us/azure/static-web-apps/)
