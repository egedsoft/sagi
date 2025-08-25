# Port Checker - IIS Connectivity Tool

A Python web application that checks if a port is open from the IIS server to a specified IP address. Built with Flask and designed to run on Windows IIS.

## Features

- **Port Connectivity Testing**: Check if specific ports are open on external IP addresses
- **Modern Web UI**: Responsive, mobile-friendly interface with real-time results
- **Detailed Results**: Shows connection status, response time, and timestamp
- **Error Handling**: Comprehensive error handling and user feedback
- **IIS Ready**: Configured to run on Windows IIS with FastCGI

## Prerequisites

### For Local Development
- Python 3.7 or higher
- pip (Python package installer)

### For IIS Deployment
- Windows Server with IIS 7.5 or higher
- Python 3.7 or higher installed on the server
- FastCGI module enabled in IIS
- wfastcgi package installed

## Installation

### 1. Clone or Download the Application
```bash
git clone <repository-url>
cd port-checker
```

### 2. Install Python Dependencies
```bash
pip install -r requirements.txt
```

### 3. Local Development Testing
```bash
python app.py
```
The application will be available at `http://localhost:5000`

## IIS Deployment

### 1. Install wfastcgi
```bash
pip install wfastcgi
wfastcgi-enable
```

### 2. Configure IIS
1. **Create a new website or application** in IIS Manager
2. **Set the physical path** to your application folder
3. **Copy all application files** to the IIS website directory
4. **Update web.config** with correct paths:
   - Update `PYTHONPATH` to match your application folder
   - Update `scriptProcessor` path to match your Python installation
   - Update `WSGI_LOG` path if needed

### 3. File Permissions
Ensure IIS_IUSRS has read and execute permissions on:
- Application folder
- Python installation directory
- wfastcgi.py file

### 4. Application Pool Settings
- Set .NET CLR Version to "No Managed Code"
- Set Managed Pipeline Mode to "Integrated"

## Configuration

### web.config Customization
Update the following paths in `web.config`:

```xml
<add key="PYTHONPATH" value="C:\inetpub\wwwroot\your-app-folder" />
<scriptProcessor="C:\Python39\python.exe|C:\Python39\Lib\site-packages\wfastcgi.py" />
```

### Environment Variables
- `PYTHONPATH`: Path to your application folder
- `WSGI_HANDLER`: Python module and app variable (default: `app.app`)
- `WSGI_LOG`: Path for wfastcgi logs

## Usage

1. **Open the web application** in your browser
2. **Enter an IP address** (supports both IP addresses and hostnames)
3. **Enter a port number** (1-65535)
4. **Click "Check Port"** to test connectivity
5. **View results** showing connection status, response time, and timestamp

## API Endpoints

### GET /
- **Description**: Main application page
- **Response**: HTML interface

### POST /check_port
- **Description**: Check port connectivity
- **Request Body**: JSON with `ip` and `port` fields
- **Response**: JSON with connection results

### GET /health
- **Description**: Health check endpoint
- **Response**: JSON with application status

## Troubleshooting

### Common Issues

1. **500 Internal Server Error**
   - Check wfastcgi logs
   - Verify Python path in web.config
   - Ensure all dependencies are installed

2. **Module Not Found Errors**
   - Verify PYTHONPATH in web.config
   - Check if virtual environment is activated (if using one)

3. **Permission Denied**
   - Ensure IIS_IUSRS has proper permissions
   - Check file and folder permissions

4. **Port Check Fails**
   - Verify firewall settings
   - Check if target service is running
   - Ensure network connectivity

### Logs
- **wfastcgi logs**: Check the path specified in `WSGI_LOG`
- **IIS logs**: Check IIS Manager > Logging
- **Python errors**: Check Windows Event Viewer

## Security Considerations

- **Input Validation**: All user inputs are validated
- **Timeout Protection**: Connection attempts have 5-second timeout
- **Error Handling**: Sensitive information is not exposed in error messages
- **Network Access**: Application can only check ports from the IIS server

## Performance

- **Connection Timeout**: 5 seconds per port check
- **Response Time**: Measured in milliseconds
- **Concurrent Requests**: Handles multiple simultaneous requests
- **Memory Usage**: Minimal memory footprint

## Development

### Project Structure
```
port-checker/
├── app.py              # Main Flask application
├── wsgi.py             # WSGI entry point for IIS
├── web.config          # IIS configuration
├── requirements.txt    # Python dependencies
├── templates/          # HTML templates
│   └── index.html     # Main UI template
└── README.md          # This file
```

### Adding Features
- **New Routes**: Add to `app.py`
- **UI Changes**: Modify `templates/index.html`
- **Dependencies**: Update `requirements.txt`

## Support

For issues related to:
- **IIS Configuration**: Check IIS documentation and logs
- **Python/Flask**: Review Flask documentation
- **wfastcgi**: Check wfastcgi documentation and logs

## License

This project is provided as-is for educational and operational purposes.
