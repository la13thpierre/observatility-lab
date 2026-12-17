#!/bin/bash
# Helper for the observability lab. Run ./lab.sh with no word to see the list.

case "$1" in

  tunnels)   # start the Grafana and app tunnels in the background
    pkill -f "kubectl port-forward" 2>/dev/null
    kubectl port-forward svc/monitoring-grafana 3000:80 -n monitoring > /dev/null 2>&1 &
    kubectl port-forward svc/shortener 8080:80 > /dev/null 2>&1 &
    sleep 2
    echo "Tunnels running: Grafana on 3000, app on 8080"
    ;;

  grafana)   # print the address to open in your browser
    echo "https://${CODESPACE_NAME}-3000.app.github.dev"
    ;;

     password)  # print the Grafana login
    echo "username: admin"
    echo -n "password: "
    kubectl get secret monitoring-grafana -n monitoring -o jsonpath="{.data.admin-password}" | base64 -d; echo
    ;;

  status)    # show autoscaler, pods, and anything not running
    kubectl get hpa
    kubectl get pods
    echo "--- not running (header only means all good) ---"
    kubectl get pods -A | grep -v Running
    ;;

  load)      # send traffic for N seconds (default 120)
    T=${2:-120}
    echo "Sending load for $T seconds..."
    for i in $(seq 1 8); do
      timeout $T bash -c 'while true; do curl -s -X POST localhost:8080/shorten -H "Content-Type: application/json" -d "{\"url\":\"https://example.com\"}" > /dev/null; done' &
    done
    for i in $(seq 1 4); do
      timeout $T bash -c 'while true; do curl -s localhost:8080/nope > /dev/null; done' &
    done
    wait
    echo "Load finished"
    ;;

  down)      # turn the app off so the alert fires
    kubectl scale deployment shortener --replicas=0
    echo "App is off. Check Grafana Alerting in about 2 minutes."
    ;;

  up)        # turn the app back on
    kubectl scale deployment shortener --replicas=2
    kubectl get pods
    ;;

  stop)      # stop tunnels and any load still running
    pkill -f "kubectl port-forward"
    pkill -f "localhost:8080"
    echo "Stopped tunnels and load"
    ;;

  rebuild)   # delete the cluster and rebuild everything (5 to 10 minutes)
    ./lab.sh stop
    ./setup.sh
    ./lab.sh tunnels
    ;;

  save)      # save everything to GitHub (optional message after the word)
    git add .
    git commit -m "${2:-Update}"
    git push
    ;;

  *)         # no word given: show the list
    echo "tunnels  = start Grafana + app tunnels (do this first)"
    echo "grafana  = show the address to open in your browser"
    echo "password = show the Grafana password"
    echo "status   = show autoscaler, pods and anything broken"
    echo "load     = send traffic for 2 min (load 300 = 5 min)"
    echo "down     = turn the app off (alert fires)"
    echo "up       = turn the app back on"
    echo "stop     = stop tunnels and load"
    echo "rebuild  = delete and rebuild the whole lab"
    echo "save     = commit and push to GitHub (save \"my message\")"
    ;;
esac
