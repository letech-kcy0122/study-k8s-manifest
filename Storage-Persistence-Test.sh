#!/bin/bash
echo "======================================"
echo "Storage Persistence Test"
echo "======================================"

NAMESPACE="frontend"
DEPLOYMENT="mvc-spring"
STORAGE_PATH="/app/file-storage"

# 1. 테스트 파일 생성
echo "1. Creating test file..."
POD=$(kubectl get pod -n $NAMESPACE -l tier=frontend -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n $NAMESPACE $POD -c mvc-spring -- sh -c "echo 'Test at $(date)' > $STORAGE_PATH/test-$(date +%s).txt"

# 2. 파일 목록 확인
echo "2. Listing files before restart..."
kubectl exec -n $NAMESPACE $POD -c mvc-spring -- ls -lh $STORAGE_PATH
FILE_COUNT_BEFORE=$(kubectl exec -n $NAMESPACE $POD -c mvc-spring -- sh -c "find $STORAGE_PATH -type f | wc -l")
echo "Files before: $FILE_COUNT_BEFORE"

# 3. Deployment 재시작
echo "3. Restarting deployment..."
kubectl rollout restart deployment $DEPLOYMENT -n $NAMESPACE
kubectl rollout status deployment $DEPLOYMENT -n $NAMESPACE --timeout=120s

# 4. 새 Pod에서 확인
echo "4. Checking files after restart..."
sleep 10
NEW_POD=$(kubectl get pod -n $NAMESPACE -l tier=frontend -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n $NAMESPACE $NEW_POD -c mvc-spring -- ls -lh $STORAGE_PATH
FILE_COUNT_AFTER=$(kubectl exec -n $NAMESPACE $NEW_POD -c mvc-spring -- sh -c "find $STORAGE_PATH -type f | wc -l")
echo "Files after: $FILE_COUNT_AFTER"

# 5. 결과
echo ""
echo "======================================"
if [ "$FILE_COUNT_BEFORE" -eq "$FILE_COUNT_AFTER" ]; then
    echo "✅ Storage persistence: SUCCESS"
    echo "   Files preserved: $FILE_COUNT_BEFORE"
else
    echo "❌ Storage persistence: FAILED"
    echo "   Before: $FILE_COUNT_BEFORE, After: $FILE_COUNT_AFTER"
fi
echo "======================================"

