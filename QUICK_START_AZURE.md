# 🚀 Quick Start: Deploy to Azure

## What You Have Ready:
✅ **Backend Code**: `azure-backend/` folder with Azure Functions code
✅ **Deployment Package**: `azure-backend-deployment.zip` ready to upload
✅ **Frontend Code**: `frontend/` folder ready to build
✅ **Documentation**: Complete deployment guides

## Option 1: Azure Portal (Recommended - Easiest)

### Backend Deployment:
1. **Go to [portal.azure.com](https://portal.azure.com)**
2. **Create Function App**:
   - Click "Create a resource" → "Function App"
   - Resource Group: Create new "mars-rover-rg"
   - Name: `mars-rover-api-$(date +%s)`
   - Runtime: Python 3.9
   - Region: East US
   - Plan: Consumption (Serverless)

3. **Deploy Code**:
   - Go to your Function App → "Deployment Center"
   - Choose "Zip Deploy"
   - Upload `azure-backend-deployment.zip`

4. **Set Environment Variable**:
   - Go to Configuration → Application settings
   - Add: `NASA_API_KEY` = `9JjogYWIPOUHJKl7RMUmM0pUuepH6wiafS8zgs0d`

5. **Test Backend**:
   - Go to Functions → mars_rover_api
   - Click "Test/Run" with `{"sol": 1000}`
   - Copy the function URL

### Frontend Deployment:
1. **Build Frontend**:
   ```bash
   cd frontend
   echo "REACT_APP_BACKEND_URL=https://YOUR_FUNCTION_URL/api/mars_rover_api" > .env.production
   yarn build
   ```

2. **Create Static Web App**:
   - Go to Azure Portal → "Create a resource" → "Static Web App"
   - Resource Group: "mars-rover-rg"
   - Name: `mars-rover-frontend-$(date +%s)`
   - Plan: Free
   - Region: Central US

3. **Deploy Frontend**:
   - Go to Static Web App → Overview
   - Click "Manage deployment token"
   - Copy the token
   - Run: `swa deploy ./build --deployment-token YOUR_TOKEN`

## Option 2: Alternative Services (If Azure Issues Persist)

### Railway (Free & Easy):
```bash
# Install Railway CLI
npm install -g @railway/cli

# Login and deploy
railway login
railway deploy
```

### Netlify + Railway:
1. Deploy backend to Railway
2. Deploy frontend to Netlify
3. Connect via environment variables

## Current Status:
- ✅ **Local Development**: Working (http://localhost:3000)
- ✅ **Backend API**: Working (http://localhost:8001)
- ✅ **Azure Code**: Ready for deployment
- ✅ **Documentation**: Complete guides available

## Files Created:
- `AZURE_DEPLOYMENT_GUIDE.md` - Complete Azure guide
- `AZURE_MANUAL_DEPLOYMENT.md` - Manual step-by-step
- `AZURE_PORTAL_DEPLOYMENT.md` - Portal-specific guide
- `azure-backend-deployment.zip` - Ready-to-deploy backend
- `azure-backend/` - Backend source code

## Next Steps:
1. **Choose your deployment method** (Azure Portal recommended)
2. **Follow the step-by-step guide**
3. **Test your deployed application**
4. **Set up monitoring and alerts**

## Support:
- **Azure Documentation**: [docs.microsoft.com/azure](https://docs.microsoft.com/en-us/azure/)
- **Function Apps**: [docs.microsoft.com/azure/azure-functions](https://docs.microsoft.com/en-us/azure/azure-functions/)
- **Static Web Apps**: [docs.microsoft.com/azure/static-web-apps](https://docs.microsoft.com/en-us/azure/static-web-apps/)

## Cost:
- **Azure**: $1-34/month
- **Railway**: $0/month (free tier)
- **Netlify + Railway**: $0/month (free tier)

Choose the option that works best for you! 🚀
