# Email Configuration for Ribbit

## Setup Instructions

### Option 1: Gmail (Recommended for Development)

1. **Enable 2-Factor Authentication on your Gmail account:**
   - Go to https://myaccount.google.com/security
   - Click on "2-Step Verification" and follow the setup

2. **Generate an App Password:**
   - Go to https://myaccount.google.com/apppasswords
   - Select "Mail" as the app
   - Select your device
   - Click "Generate"
   - Copy the 16-character password

3. **Create a .env file in the project root:**
   ```bash
   cp .env.example .env
   ```

4. **Edit the .env file with your credentials:**
   ```
   GMAIL_USERNAME=your-email@gmail.com
   GMAIL_PASSWORD=xxxx-xxxx-xxxx-xxxx  # The 16-character app password
   ```

5. **Restart your Rails server** to load the new environment variables

### Option 2: Other Email Providers

For other email providers (SendGrid, Mailgun, etc.), you'll need to update the SMTP settings in `config/environments/development.rb`:

```ruby
config.action_mailer.smtp_settings = {
  address:              'smtp.your-provider.com',
  port:                 587,
  domain:               'your-domain.com',
  user_name:            ENV['EMAIL_USERNAME'],
  password:             ENV['EMAIL_PASSWORD'],
  authentication:       'plain',
  enable_starttls_auto: true
}
```

### Option 3: Local Testing (No Real Emails)

If you want to test without sending real emails, you can switch back to letter_opener:

In `config/environments/development.rb`, change:
```ruby
config.action_mailer.delivery_method = :letter_opener
```

This will open emails in your browser instead of sending them.

## Troubleshooting

### Gmail "Less secure app access" Error
- You must use an App Password, not your regular Gmail password
- Make sure 2-factor authentication is enabled

### Connection Timeout
- Check your firewall settings
- Some networks block SMTP ports (25, 587, 465)
- Try using port 465 with SSL if 587 doesn't work

### Authentication Failed
- Double-check your email and app password
- Make sure there are no extra spaces in your .env file
- Restart the Rails server after changing .env