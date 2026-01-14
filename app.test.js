const request = require('supertest');
const app = require('./app');

describe('CI/CD Pipeline App Tests', () => {
  describe('GET /', () => {
    it('should return welcome message', async () => {
      const response = await request(app).get('/');
      expect(response.statusCode).toBe(200);
      expect(response.body).toHaveProperty('message');
      expect(response.body.message).toBe('Welcome to CI/CD Pipeline Demo App');
      expect(response.body).toHaveProperty('version', '1.0.0');
      expect(response.body).toHaveProperty('timestamp');
    });
  });

  describe('GET /health', () => {
    it('should return healthy status', async () => {
      const response = await request(app).get('/health');
      expect(response.statusCode).toBe(200);
      expect(response.body).toHaveProperty('status', 'healthy');
      expect(response.body).toHaveProperty('uptime');
      expect(response.body).toHaveProperty('timestamp');
    });
  });

  describe('GET /api/hello', () => {
    it('should return hello world by default', async () => {
      const response = await request(app).get('/api/hello');
      expect(response.statusCode).toBe(200);
      expect(response.body).toHaveProperty('message', 'Hello, World!');
      expect(response.body).toHaveProperty('timestamp');
    });

    it('should return personalized greeting', async () => {
      const response = await request(app).get('/api/hello?name=Jenkins');
      expect(response.statusCode).toBe(200);
      expect(response.body).toHaveProperty('message', 'Hello, Jenkins!');
    });
  });

  describe('POST /api/echo', () => {
    it('should echo the request body', async () => {
      const testData = { test: 'data', value: 123 };
      const response = await request(app)
        .post('/api/echo')
        .send(testData);
      expect(response.statusCode).toBe(200);
      expect(response.body).toHaveProperty('echo');
      expect(response.body.echo).toEqual(testData);
      expect(response.body).toHaveProperty('timestamp');
    });
  });

  describe('GET /api/info', () => {
    it('should return app information', async () => {
      const response = await request(app).get('/api/info');
      expect(response.statusCode).toBe(200);
      expect(response.body).toHaveProperty('app', 'CI/CD Pipeline Demo');
      expect(response.body).toHaveProperty('version', '1.0.0');
      expect(response.body).toHaveProperty('environment');
      expect(response.body).toHaveProperty('node_version');
      expect(response.body).toHaveProperty('platform');
      expect(response.body).toHaveProperty('timestamp');
    });
  });

  describe('404 Handler', () => {
    it('should return 404 for unknown routes', async () => {
      const response = await request(app).get('/nonexistent');
      expect(response.statusCode).toBe(404);
      expect(response.body).toHaveProperty('error', 'Not Found');
      expect(response.body).toHaveProperty('path', '/nonexistent');
    });
  });
});
