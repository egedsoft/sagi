from flask import Flask, render_template, request, jsonify
import socket
import threading
import time
from datetime import datetime

app = Flask(__name__)

def check_port(ip, port, timeout=5):
    """
    Check if a port is open on a given IP address
    Returns: (is_open, response_time, error_message)
    """
    try:
        start_time = time.time()
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(timeout)
        
        result = sock.connect_ex((ip, port))
        response_time = round((time.time() - start_time) * 1000, 2)  # in milliseconds
        
        sock.close()
        
        if result == 0:
            return True, response_time, None
        else:
            return False, response_time, f"Connection failed (error code: {result})"
            
    except socket.gaierror as e:
        return False, 0, f"DNS resolution failed: {str(e)}"
    except socket.timeout:
        return False, 0, "Connection timed out"
    except Exception as e:
        return False, 0, f"Error: {str(e)}"

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/check_port', methods=['POST'])
def check_port_route():
    try:
        data = request.get_json()
        ip = data.get('ip', '').strip()
        port = data.get('port', '').strip()
        
        # Validation
        if not ip:
            return jsonify({'error': 'IP address is required'}), 400
        
        if not port:
            return jsonify({'error': 'Port is required'}), 400
        
        try:
            port_num = int(port)
            if port_num < 1 or port_num > 65535:
                return jsonify({'error': 'Port must be between 1 and 65535'}), 400
        except ValueError:
            return jsonify({'error': 'Port must be a valid number'}), 400
        
        # Check if port is open
        is_open, response_time, error = check_port(ip, port_num)
        
        result = {
            'ip': ip,
            'port': port_num,
            'is_open': is_open,
            'response_time': response_time,
            'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'status': 'open' if is_open else 'closed',
            'error': error
        }
        
        return jsonify(result)
        
    except Exception as e:
        return jsonify({'error': f'Server error: {str(e)}'}), 500

@app.route('/health')
def health():
    return jsonify({'status': 'healthy', 'timestamp': datetime.now().isoformat()})

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
