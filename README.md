# Keepalived High-Availability Lab

This lab is designed to demonstrate the use of Keepalived in a Docker environment. This way, we can quickly deploy 2 docker containers with with Keepalived already configured: a highly available setup with Nginx in Docker. It shows how two nodes can work together, with Keepalived managing a shared Virtual IP that automatically fails over from one node to the other. Perfect for learning, testing, or just playing around with HA concepts.

About Keepalived: 
- [https://www.keepalived.org/](https://www.keepalived.org/)
- [Youtube: Techno Tim on Keepalived](https://www.youtube.com/watch?v=hPfk0qd4xEY)

## What's inside

- Two Debian-based containers: `node1` and `node2`
- Nginx running on each, with slightly different HTML (So you can tell who's responding)
- Keepalived managing a shared Virtual IP (`172.20.0.100`)
- Simple scripts and configs to make it all work

Notes: 

1. The Keepalived passwords set are extremely weak since this is only an educational lab. Their purpose is to keepalived sync between nodes via VRRP, and it's a required field. Of course, in a real environment, we'd use stronger authentication.
2. Heads up: This configuration creates a new docker network, specifically for this scenario. 

## How to get it running

1. Clone the repo and jump into the directory:

```bash
git clone https://github.com/Argandov/keepalived-docker-lab.git
cd keepalived-docker-lab
```

2. Configure both nodes' keepalived.conf files to suit your needs, build and start the containers:

```bash
docker-compose up -d --build
```

3. Check that both nodes are up:

```bash
docker-compose ps
```

You should see `node1` and `node2` running.

## How to test

### Check the nodes directly

Open your browser and visit:

- [http://localhost:8081](http://localhost:8081) — should see "Hello from Node 1 (MASTER)"
- [http://localhost:8082](http://localhost:8082) — should see "Hello from Node 2 (BACKUP)"

### Test the VIP

Inside either container, run:

```bash
docker-compose exec node1 curl http://172.20.0.100
```

You should see the HTML from Node 1. Do the same from `node2`:

```bash
docker-compose exec node2 curl http://172.20.0.100
```

It should still show Node 1, since it's the current master.

### Simulate a failover

Stop Nginx on `node1`:

```bash
docker-compose exec node1 service nginx stop
```

Watch the logs:

```bash
docker-compose logs -f
```

You’ll see `node1` stepping down and `node2` taking over as master.

Test the VIP again from `node2`:

```bash
docker-compose exec node2 curl http://172.20.0.100
```

Now, it should show Node 2's HTML. That’s failover in action.

### Bring Node 1 back

Start Nginx on `node1`:

```bash
docker-compose exec node1 service nginx start
```

It will preempt `node2` and become master again. Test the VIP:

```bash

docker-compose exec node2 curl http://172.20.0.100
```

You should see Node 1’s content again.

## Cleanup

When you're done, shut everything down:

```bash
docker-compose down
```
