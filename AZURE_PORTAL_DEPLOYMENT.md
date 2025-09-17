# 🚀 Azure Portal Deployment Guide

Since we're experiencing Azure CLI subscription issues, let's use the Azure Portal for deployment.

## Step 1: Deploy Backend (Azure Functions) via Portal

### 1.1 Create Function App
1. Go to [portal.azure.com](https://portal.azure.com)
2. Click "Create a resource"
3. Search for "Function App" and select it
4. Click "Create"

### 1.2 Configure Function App
- **Resource Group**: Create new "mars-rover-rg"
- **Function App name**: `mars-rover-api-$(date +%s)`
- **Runtime stack**: Python
- **Version**: 3.9
- **Region**: East US
- **Operating System**: Linux
- **Plan**: Consumption (Serverless)

### 1.3 Deploy Function Code
1. Go to your Function App
2. Click "Deployment Center"
3. Choose "Local Git" or "Zip Deploy"
4. Upload the `azure-backend` folder as a zip file

### 1.4 Set Environment Variables
1. Go to Configuration > Application settings
2. Add new setting:
   - **Name**: `NASA_API_KEY`
   - **Value**: `9JjogYWIPOUHJKl7RMUmM0pUuepH6wiafS8zgs0d`

### 1.5 Test Backend
1. Go to Functions > mars_rover_api
2. Click "Test/Run"
3. Test with: `{"sol": 1000}`
4. Copy the function URL

## Step 2: Deploy Frontend (Azure Static Web Apps) via Portal

### 2.1 Create Static Web App
1. Go to [portal.azure.com](https://portal.azure.com)
2. Click "Create a resource"
3. Search for "Static Web App" and select it
4. Click "Create"

### 2.2 Configure Static Web App
- **Resource Group**: Use existing "mars-rover-rg"
- **Name**: `mars-rover-frontend-$(date +%s)`
- **Plan type**: Free
- **Region**: Central US
- **Source**: GitHub (if you have a repo) or Other

### 2.3 Deploy Frontend Code
1. Build your frontend:
   ```bash
   cd frontend
   echo "REACT_APP_BACKEND_URL=https://YOUR_FUNCTION_URL/api/mars_rover_api" > .env.production
   yarn build
   ```

2. If using GitHub:
   - Connect your repository
   - Set build command: `cd frontend && yarn build`
   - Set app location: `/frontend`
   - Set output location: `build`

3. If using manual deployment:
   - Go to Static Web App > Overview
   - Click "Manage deployment token"
   - Copy the token
   - Use Static Web Apps CLI:
     ```bash
     swa deploy ./frontend/build --deployment-token YOUR_TOKEN
     ```

## Step 3: Test Complete Application

1. **Get Frontend URL**
   - Go to Static Web App > Overview
   - Copy the URL

2. **Test Application**
   - Open the URL in your browser
   - Verify all features work correctly

## Alternative: Use Azure Storage for Frontend

If Static Web Apps doesn't work, use Azure Storage:

### 3.1 Create Storage Account
1. Go to Storage accounts > Create
2. Resource Group: mars-rover-rg
3. Name: `marsrover$(date +%s)`
4. Region: East US
5. Performance: Standard
6. Redundancy: LRS

### 3.2 Enable Static Website
1. Go to your Storage Account
2. Go to Data management > Static website
3. Enable static website hosting
4. Index document: `index.html`
5. Error document: `index.html`

### 3.3 Upload Frontend
1. Go to Containers > `$web`
2. Upload all files from `frontend/build/`
3. Set public access level to "Blob"

### 3.4 Get Website URL
1. Go to Static website
2. Copy the Primary endpoint URL

## Troubleshooting

### Common Issues:
1. **Function not working**: Check Python version and dependencies
2. **CORS errors**: Verify backend URL in frontend environment
3. **Static Web App not loading**: Check build output and file structure

### Useful Commands:
```bash
# Test backend locally
cd azure-backend
func start

# Test frontend locally
cd frontend
yarn start
```

## Cost Estimation
- **Function App**: $0-20/month (1M requests free)
- **Static Web App**: $0-9/month (100GB bandwidth free)
- **Storage Account**: $1-5/month
- **Total**: $1-34/month

## Next Steps
1. Set up custom domain
2. Configure monitoring
3. Set up CI/CD pipeline
4. Add database for persistence
