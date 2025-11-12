# ==============================
# Lab 5 Deployment Automation (Windows)
# ==============================

# --- CONFIGURATION ---
$projectPath = "C:\Users\achra\Desktop\devops 2\administration d'une platforme de conteneurs\lab5\app"
$imageName = "achrefs161/lab5-nextjs:latest"
$vmUser = "achref"
$vmIP = "192.168.50.30"
$vmK8sFolder = "/home/achref/lab5/k8s"

Write-Host "=== Building Docker image ==="
cd "$projectPath"
docker build -t $imageName .

Write-Host "=== Pushing image to Docker Hub ==="
docker push $imageName

Write-Host "=== Copying YAML files to K3s VM ==="
scp "$projectPath\k8s\*.yaml" "$vmUser@$vmIP:$vmK8sFolder"

Write-Host "=== Applying Kubernetes manifests ==="
ssh "$vmUser@$vmIP" "kubectl apply -f $vmK8sFolder"

Start-Sleep -Seconds 10

Write-Host "=== Creating 'users' table in PostgreSQL ==="
$podName = ssh "$vmUser@$vmIP" "kubectl get pods -l app=lab5-db -o jsonpath='{.items[0].metadata.name}'"
ssh "$vmUser@$vmIP" "kubectl exec -it $podName -- psql -U postgres -d appdb -c `"CREATE TABLE IF NOT EXISTS users (id SERIAL PRIMARY KEY, name VARCHAR(100), email VARCHAR(150) UNIQUE, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);`""

Write-Host "=== Deployment complete! ==="
Write-Host "Access app at http://$vmIP:30080"
