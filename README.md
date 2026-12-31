# Cinema Ticketing System

This is a **Django-based event ticketing system** that allows users to view events, select tickets, and make payments using several different payment gateways. 
The project tracks available seats for each event, handles ticket purchases, and integrates with `django-payments` for seamless payment processing.

## 🚀 Features

- **Event Management**: Create, update, and display events with customizable seat limits and price classes.
- **Ticketing**: Dynamically assign unique seat numbers to tickets and track their availability.
- **Payments**: Secure Stripe integration for handling payments via `django-payments`. Custom payment in advance payment gateway support.
- **UUIDs for Tickets**: Non-obvious unique ticket identifiers for security.
- **Admin Dashboard**: Group tickets by event and manage them in the Django Admin panel.

## 🧰 Tech Stack

- **Backend**: Django 5.x
- **Frontend**: HTML, CSS (basic templates)
- **Payment Integration**: `django-payments`
- **Database**: SQLite (default, configurable for other DBs)
- **Human Identification**: ReCAPTCHA via `django-reCAPTCHA`

---

## 🛠️ Installation

### 1. Set Up a Virtual Environment

```bash
python -m venv event_venv
source event_venv/bin/activate  # On Windows: event_venv\Scripts\activate
```

Use for example [direnv](https://direnv.net/) for automatic environment activation.
Here is an example `.envrc` file for this project:

```bash
source bin/activate
```

### 2. Clone the Repository

```bash
cd event_venv
git clone https://github.com/Kreolis/cinema_ticketing
cd cinema_ticketing
```

### 3. Install Dependencies

```bash
pip install -r requirements.txt
```

Install rabbitmq:

```bash
sudo apt-get install rabbitmq-server
yay -S rabbitmq
```

After that start and enable the rabbitmq server:

```bash
sudo systemctl start rabbitmq
sudo systemctl enable rabbitmq
```

Don't forget to setup rabbitmq and create a user for it:

```bash
sudo rabbitmqctl add_user yourusername yourpassword
sudo rabbitmqctl add_vhost yourvhost
sudo rabbitmqctl set_user_tags yourusername yourtag
sudo rabbitmqctl set_permissions -p yourvhost yourusername ".*" ".*" ".*"
```

Please also follow the instructions in the [Celery documentation](https://docs.celeryq.dev/en/stable/getting-started/backends-and-brokers/rabbitmq.html#broker-rabbitmq) to set up RabbitMQ with Django.

### 4. Set Up the `.env` File

```bash
cd code
```

Create a `.env` file in the `code/cinema_tickets` folder by copying the `template.env` and add at least replace `YourDjangoSecretKey` with a secret key for Django.

To be able to send emails add

```bash
  EMAIL_HOST=localhost
  EMAIL_PORT=587
  EMAIL_USE_TLS=True
  EMAIL_HOST_USER=your-email@example.com
  EMAIL_HOST_PASSWORD=your-email-password
  DEFAULT_FROM_EMAIL=your-email@example.com
```

If you want to use the Stripe payment gateway, add your Stripe keys:

```bash
  USE_STRIPE=True
  STRIPE_SECRET_KEY=your-stripe-secret-key
  STRIPE_PUBLIC_KEY=your-stripe-public-key
  STRIPE_WEBHOOK_SECRET=whsec_test_secret
```

For Stripe support one needs to install the following

```bash
  pip install django-payments[stripe]
```

> ⚠️ **Warning:** Currently PayPal is untested and might not work out of the box. If you want to use it, make sure to test it properly before using it in production.

Paypal gateway support can be added with the following variables:

```bash
  USE_PAYPAL=True
  PAYPAL_CLIENT_ID=your-paypal-client-id
  PAYPAL_SECRET_KEY=your-paypal-secret-key
```

> ⚠️ **Warning:** Currently SOFORT / KLARNA is untested and might not work out of the box. If you want to use it, make sure to test it properly before using it in production.

For SOFORT / KLARNA support add the following variables:
(currently untested!)

```bash
  USE_SOFORT=True
  SOFORT_KLARNA_ID=your-sofort-klarna-id
  SOFORT_KLARNA_KEY=your-sofort-klarna-key
  SOFORT_KLARNA_PROJECT_ID=your-sofort-klarna-project-id
```

For Klarna support one needs to install the following

```bash
  pip install xmltodict
```

For ReCAPTCHA support add `YourMyRecaptchaKey` / `YourRecaptchaPrivateKey`.

If you want to use a postgres database set `USE_POSTGRES` to `True` and add the following variables:

```bash
  POSTGRES_DB=your-db-name
  POSTGRES_USER=your-db-user
  POSTGRES_PASSWORD=your-db-password
  POSTGRES_HOST=your-db-host
  POSTGRES_PORT=your-db-port
```

If you want to use a MariaDB/MySQL database instead, set `USE_MYSQL` to `True` and add the following variables (a `utf8mb4` connection charset is configured automatically):

```bash
  MYSQL_DATABASE=your-db-name
  MYSQL_USER=your-db-user
  MYSQL_PASSWORD=your-db-password
  MYSQL_HOST=your-db-host
  MYSQL_PORT=your-db-port
```

Depending on your setup you might also want to change the `CELERY_BROKER_URL` and `CELERY_RESULT_BACKEND` variables to match your RabbitMQ configuration.

```bash
  CELERY_BROKER_URL='amqp://yourusername:yourpassword@localhost:5672/yourvhost'
  CELERY_RESULT_BACKEND='django-db'
```

Additionally, add flower credentials for monitoring celery tasks:

```bash
  FLOWER_USERNAME='your-flower-username'
  FLOWER_PASSWORD='your-flower-password'
```

When running the application behind a reverse proxy (e.g. Apache or nginx) in production, additionally set:

```bash
  PAYMENT_HOST=your-hostname:443
  PAYMENT_PROTOCOL=https
  CSRF_TRUSTED_ORIGINS=https://your-hostname
  SECURE_PROXY_SSL_HEADER=HTTP_X_FORWARDED_PROTO,https
```

`PAYMENT_HOST` is the public host django-payments uses for callbacks and webhooks - external
payment providers must be able to reach it, so `localhost` only works for local development.

### 5.1 Apply Migrations

```bash
python manage.py makemigrations
python manage.py migrate
```

### 5.2 Create user groups and permissions

This project uses Django's built-in groups and permissions system to manage access control. To set up the necessary groups and permissions, run the following command:

```bash
python manage.py create_groups
```

The following groups will be created:

- **Admin**: Full access to all features and permissions.
- **Accountant**: Can manage orders, price classes, and send confirmation emails.
- **Ticket Managers**: Can manage events and tickets for their assigned locations.

For ticket managers you need to assign the user to the TicketMaster Model in the admin panel. This model is used to link users to the locations they manage. Make sure to set the `is_active` field to `True` for the user and the TicketMaster object.

### 6. Run the Development Server

```bash
python manage.py runserver
```

For periodic tasks, run the Celery worker in a separate terminal:

```bash
python manage.py celery
```

Make sure that RabbitMQ is running before starting the Celery worker.

---

## 🚢 Production Deployment

The `Dockerfile` runs the application with `gunicorn` by default. For a production deployment behind a reverse proxy (Apache/nginx):

1. Set `DJANGO_DEBUG=False`, `ALLOWED_HOSTS` and, for payment gateways, `PAYMENT_HOST` (see the `.env` documentation above).
2. Collect static files once (they are served by the reverse proxy, not by gunicorn):

   ```bash
   python manage.py collectstatic
   ```

3. Apply migrations and set up the groups once (see sections 5.1/5.2 above).
4. Run the image; it serves the application on port 8000:

   ```bash
   docker build -t cinema_ticketing .
   docker run --env-file code/cinema_tickets/.env -p 127.0.0.1:8000:8000 cinema_ticketing
   ```

   Only publish the port on localhost and let the reverse proxy handle TLS.

For a full stack, `docker-compose.prod.yml` provides a hardened setup
(gunicorn, pinned broker image, healthchecks, database and broker ports not
published). Broker credentials are configured via `RABBITMQ_USER`,
`RABBITMQ_PASS` and `RABBITMQ_VHOST` (environment or a `.env` file next to the
compose file), everything else lives in `code/cinema_tickets/.env`:

```bash
   docker compose -f docker-compose.prod.yml run --rm web python manage.py makemigrations
   docker compose -f docker-compose.prod.yml run --rm web python manage.py migrate
   docker compose -f docker-compose.prod.yml run --rm web python manage.py create_groups
   docker compose -f docker-compose.prod.yml up -d --build
   docker compose -f docker-compose.prod.yml exec web python manage.py collectstatic
```

---

## 📄 Usage

### Accessing the Site

- Open your browser and navigate to `http://127.0.0.1:8000/`.
- View the list of upcoming events on the homepage.
- Click an event to select tickets and proceed to payment.

### Admin Panel

- Navigate to `http://127.0.0.1:8000/admin/` to manage events, tickets, and payments.
- Create a superuser with:
  
```bash
python manage.py createsuperuser
```

### Payment Flow

1. Select tickets for an event.
2. Enter payment details on the checkout page.
3. On successful payment, you will be redirected to a confirmation page.

### 🏢 Deployment with Nginx

To deploy this project with Nginx, follow these steps:

#### Set Up uWSGI

Install [uWSGI](https://wiki.archlinux.org/title/UWSGI) and create a folder named `vassals` under `/etc/uwsgi`.
Create a file called `cinema_ticketing.ini` inside the `vassals` folder.

```ini
[uwsgi]
# Requires PCRE support compiled into uWSGI
route-run       = fixpathinfo:
plugins         = python

# Django-related settings
# the base directory (full path)
chdir           = /path/to/your/event_venv/cinema_ticketing/code
# Django's wsgi file
module          = cinema_tickets.wsgi:application
# the virtualenv (full path)
home            = /path/to/your/event_venv
virtualenv      = /path/to/your/event_venv

py-autoreload = 1

# process-related settings
# master
master          = true
# maximum number of worker processes
processes       = 10
# the socket (use the full path to be safe
socket          = /path/to/your/event_venv/cinema_ticketing/cinema_tickets_uwsgi.sock
# ... with appropriate permissions - may be needed
chmod-socket    = 660
uid             = www-data # or nginx (the user that governs your websites)
gid             = www-data # or nginx (the user that governs your websites)

# clear environment on exit
vacuum          = true

# set an environment variable
env             = DJANGO_SETTINGS_MODULE=cinema_tickets.settings
# respawn processes taking more than 20 seconds
harakiri        = 20
# limit the project to 128 MB
#limit-as = 128
# respawn processes after serving 5000 requests
max-requests    = 4999

#buffer-size        = 32768

daemonize       = /var/log/uwsgi/cinema_ticketing.log
```

Enable and start the uWSGI emperor service to start serving the side.

```bash
systemctl enable emperor.uwsgi.service
systemctl start emperor.uwsgi.service
```

One can run Celery in the background. First, navigate to the project's code directory where `manage.py` is located:

```bash
cd /path/to/your/cinema_ticketing/code
celery -A cinema_tickets worker --beat --loglevel=info
```

Or you can manage celery as a systemd service. Create a file named `cinema_celery.service` in the `/etc/systemd/system/` directory with the following content:

```ini
[Unit]
Description=Cinema Ticketing Celery Worker
After=network.target rabbitmq-server.service

[Service]
Type=simple
User=www-data # or nginx (the user that governs your websites)
Group=www-data # or nginx (the user that governs your websites)
WorkingDirectory=/path/to/your/cinema_ticketing/code
Environment="PATH=/path/to/your/event_venv/bin"
Environment="VIRTUAL_ENV=/path/to/your/event_venv"
ExecStart=/path/to/your/event_venv/bin/celery -A cinema_tickets worker --beat --loglevel=info

Restart=on-failure
RestartSec=10s

[Install]
WantedBy=multi-user.target
```

To enable and start the Celery service, run:

```bash
sudo systemctl enable cinema_celery.service
sudo systemctl start cinema_celery.service
```

For monitoring Celery tasks, you can run Flower manually. First, navigate to the project's code directory:

```bash
cd /path/to/your/cinema_ticketing/code
celery -A cinema_tickets flower --basic_auth=username:password --port=5555
```

Or you can manage Flower as a systemd service. Create a file named `cinema_flower.service` in the `/etc/systemd/system/` directory:

```ini
[Unit]
Description=Cinema Ticketing Flower Celery Monitoring
After=network.target rabbitmq-server.service cinema_celery.service
Requires=cinema_celery.service

[Service]
Type=simple
User=www-data # or nginx (the user that governs your websites)
Group=www-data # or nginx (the user that governs your websites)
WorkingDirectory=/path/to/your/cinema_ticketing/code
Environment="PATH=/path/to/your/event_venv/bin"
Environment="VIRTUAL_ENV=/path/to/your/event_venv"
EnvironmentFile=/path/to/your/cinema_ticketing/code/.env
ExecStart=/path/to/your/event_venv/bin/celery -A cinema_tickets flower --url_prefix=/flower --basic_auth=${FLOWER_USERNAME}:${FLOWER_PASSWORD} --port=5555

Restart=on-failure
RestartSec=10s

[Install]
WantedBy=multi-user.target
```

To enable and start the Flower service:

```bash
sudo systemctl enable cinema_flower.service
sudo systemctl start cinema_flower.service
```

Then access Flower at `http://your-server:5555` using the credentials from your `.env` file. For production, it's recommended to put Flower behind Nginx with proper authentication and SSL.

#### Manage Translation and Static

If you want to translate your application to a different language or want to modify the strings used in this website you have to generate a new translation locale with rosetta. Run this in your `cinema_ticketing/code` application folder.

```bash
django-admin makemessages -l <language_code>
```

Do not forget to compile your translations:

```bash
python manage.py compilemessages
```

Make sure to collect your static files like .css so that your website is properly styled. Run this in your `cinema_ticketing/code` application folder.

```bash
python manage.py collectstatic
```

#### Configure Nginx

Install Nginx and create a new configuration file for your project in `/etc/nginx/sites-available/` named `cinema_ticketing`.

```nginx
server {
    listen 80;
    server_name your_domain_or_IP;

    root /path/to/your/event_venv/cinema_ticketing/code;

    location = /favicon.ico { access_log off; log_not_found off; }
    location /static {
        alias /path/to/your/event_venv/cinema_ticketing/code/static;
    }

    location / {
        include         uwsgi_params;
        uwsgi_pass      unix:/path/to/your/event_venv/cinema_ticketing/cinema_tickets_uwsgi.sock;
    }

    error_log /var/log/nginx/cinema_ticketing_error.log;
    access_log /var/log/nginx/cinema_ticketing_access.log;
}
```

To add flower support add the following to your nginx configuration:

```nginx
    location /flower/ {
        proxy_pass http://127.0.0.1:5555/flower/;
    }
```

Enable the configuration by creating a symbolic link to it in the `/etc/nginx/sites-enabled/` directory.

```bash
sudo ln -s /etc/nginx/sites-available/cinema_ticketing /etc/nginx/sites-enabled
```

Test the Nginx configuration and restart the service.

```bash
sudo nginx -t
sudo systemctl restart nginx
```

### Configure Celery and RabbitMQ

Make sure RabbitMQ is installed and running on your server. You can check its status with:

```bash
sudo systemctl status rabbitmq-server
```

Run Celery worker in the background to handle asynchronous tasks with periodic tasks enabled:

```bash
celery -A cinema_tickets worker --beat --loglevel=info --detach
```

To enable automatic restarts of the celery worker you can use the management command provided in this project. Run this in your `cinema_ticketing` application folder.

```bash
python manage.py celery
```

This will automatically run the server and the celery worker with the correct log level based on the `DEBUG` setting in your `.env` file. It will also kill any existing celery processes before starting new ones.

You can check the celery status with flower. Start flower in a separate terminal:

```bash
python manage.py flower
```

This will start flower on port 5555. You can access it by navigating to `http://your_domain_or_IP:5555/` in your browser. Use the credentials you set in the `.env` file to log in. The command ensures automatic restarts of the flower process as well, so you can monitor your celery tasks and workers effectively.

#### Test the Deployment

Visit your server's IP address or domain in your browser to ensure the application is running correctly.

---

## 🛠️ Troubleshooting

### Common Issues

- **Stripe Keys Not Working**: Ensure they are correctly set in the `.env` file.
- **Migrations Fail**: Delete the `db.sqlite3` file and the `migrations` folder in your app, then re-run:

  ```bash
  python manage.py makemigrations
  python manage.py migrate
  ```

- **Database Tables are missing**: Create migrations explicitly for the app:

  ```bash
  python manage.py makemigrations events
  python manage.py migrate events
  ```

- **Branding object makemigrations OperationalError**: Make sure the branding object is_active is set to FALSE and try again

---

## 💡 Contributing

We welcome contributions to this project! To contribute:

1. Fork the repository.
2. Create a new branch for your feature or bugfix.
3. Submit a pull request with a detailed description.

### 📝 To-Do List

Nice to have:

- [ ] admin stays logged in forever

Version 4:

- [ ] Option to: Add user authentication for ticket buyers.
- [ ] test and verify paypal integration
- [ ] test and verify sofort/klarna integration
- [ ] test and verify custom wero payment gateway integration

### Handy Developing Things

It possible to display all permissions that are currently managed by django with the following command.

```bash
python manage.py show_permissions
```

Additionally, a command can be used to send the global statistics email:

```bash
python manage.py send_statistics_as_mail
```

### 👨‍💼 Main Contributors

- **Kreolis** - Lead Developer ([GitHub](https://github.com/kreolis))

### 🙇 Buy Me a Coffee

If you found this project helpful, consider supporting us:
[Buy Me a Coffee](https://www.buymeacoffee.com/kreolis)

---

## Contact

For any questions or issues, please email: `info@kreolis.net`.
🙇 Buy Me a Coffee


---

## ⚠️ License

This project is licensed under the [GNU General Public License v3.0](LICENSE). Feel free to use and modify it as needed.

### GNU GPLv3

Permissions of this strong copyleft license are conditioned on making available complete source code of licensed works and modifications, which include larger works using a licensed work, under the same license. Copyright and license notices must be preserved. Contributors provide an express grant of patent rights. 
Closed code distributions are not allowed with this license.
