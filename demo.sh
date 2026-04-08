#!/bin/bash

echo "DEMO KUBERNETES"
echo "=========================="

read -p "Appuie sur Entrée pour vérifier le cluster..."

minikube status
kubectl get nodes

echo ""
echo "PARTIE 1 - HPA"
echo "=========================="
read -p "Appuie sur Entrée pour déployer le prototype HPA..."

cd "prototype-hpa/k8s" || exit 1
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl apply -f hpa.yaml

echo ""
echo "Etat initial HPA :"
kubectl get hpa
kubectl get pods | grep hpa-app

read -p "Appuie sur Entrée pour lancer le port-forward HPA..."
kubectl port-forward service/hpa-service 8081:80 >/tmp/pf_hpa.log 2>&1 &
PF_HPA=$!
sleep 3

echo ""
echo "Test de l'endpoint /load"
curl http://localhost:8081/load
echo ""

read -p "Appuie sur Entrée pour générer la charge CPU..."
(while true; do curl -s http://localhost:8081/load >/dev/null; done) &
LOAD_HPA=$!

echo ""
echo "Observation du scaling pendant 20 secondes..."

kubectl get pods -w > /tmp/hpa_watch.log 2>&1 &
WATCH_HPA=$!
sleep 20

kill $WATCH_HPA 2>/dev/null

echo ""
echo "Pods HPA observés :"
grep hpa-app /tmp/hpa_watch.log

echo ""
echo "Arrêt de la charge HPA..."
kill $LOAD_HPA 2>/dev/null
kill $PF_HPA 2>/dev/null
sleep 5

echo ""
echo "Etat HPA après charge :"
kubectl get hpa
kubectl get pods | grep hpa-app

read -p "Appuie sur Entrée pour passer à la partie PROBES..."

echo ""
echo "PARTIE 2 - PROBES"
echo "=========================="

cd "../../prototype-probes/k8s" || exit 1
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml

echo ""
echo "Etat initial probes :"
kubectl get pods | grep probe-app

read -p "Appuie sur Entrée pour lancer le port-forward probes..."
kubectl port-forward service/probe-service 8082:80 >/tmp/pf_probe.log 2>&1 &
PF_PROBE=$!
sleep 3

echo ""
echo "Test des endpoints :"
echo "health:"
curl http://localhost:8082/health
echo ""
echo "ready:"
curl http://localhost:8082/ready
echo ""
echo "data:"
curl http://localhost:8082/data
echo ""

read -p "Appuie sur Entrée pour provoquer la panne..."

kubectl get pods -w > /tmp/probe_watch.log 2>&1 &
WATCH_PROBE=$!

(while true; do curl -s http://localhost:8082/data; echo ""; done) &
LOAD_PROBE=$!

echo ""
echo "Attente de 105 secondes pour observer readiness puis redémarrage..."
sleep 105

kill $WATCH_PROBE 2>/dev/null

echo ""
echo "Pods PROBES observés :"
grep probe-app /tmp/probe_watch.log

echo ""
echo "Etat final probes :"
kubectl get pods | grep probe-app

echo ""
echo "Arrêt des processus..."
kill $LOAD_PROBE 2>/dev/null
kill $PF_PROBE 2>/dev/null

echo ""
echo "DEMO TERMINEE"