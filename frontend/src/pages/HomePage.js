import React from 'react';
import { Button, Container, Row, Col, Navbar, Nav } from 'react-bootstrap';
import { useAuth } from '../context/AuthContext';
import { Link, useNavigate } from 'react-router-dom';

const HomePage = () => {
  const { currentUser, logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate('/');
  };

  return (
    <div>
      <Navbar bg="light" expand="lg">
        <Container>
          <Navbar.Brand as={Link} to="/">Demo App</Navbar.Brand>
          <Navbar.Toggle aria-controls="basic-navbar-nav" />
          <Navbar.Collapse id="basic-navbar-nav">
            <Nav className="me-auto">
              <Nav.Link as={Link} to="/">首页</Nav.Link>
              {currentUser && (
                <Nav.Link as={Link} to="/private">私有页面</Nav.Link>
              )}
            </Nav>
            <Nav>
              {currentUser ? (
                <>
                  <Nav.Link disabled>欢迎，{currentUser.username}</Nav.Link>
                  <Button variant="outline-primary" onClick={handleLogout}>登出</Button>
                </>
              ) : (
                <>
                  <Nav.Link as={Link} to="/login">登录</Nav.Link>
                  <Nav.Link as={Link} to="/register">注册</Nav.Link>
                </>
              )}
            </Nav>
          </Navbar.Collapse>
        </Container>
      </Navbar>

      <Container className="mt-5">
        <Row className="justify-content-center">
          <Col md={8}>
            <div className="text-center">
              <h1>欢迎使用Demo应用</h1>
              <p className="lead">这是一个前后端分离的应用示例</p>
              
              {!currentUser ? (
                <div className="mt-4">
                  <p>请登录或注册以体验完整功能</p>
                  <Button variant="primary" as={Link} to="/login" className="mr-2">登录</Button>
                  <Button variant="secondary" as={Link} to="/register">注册</Button>
                </div>
              ) : (
                <div className="mt-4">
                  <p>您已成功登录，可以访问私有页面</p>
                  <Button variant="primary" as={Link} to="/private">访问私有页面</Button>
                </div>
              )}
            </div>
          </Col>
        </Row>
      </Container>
    </div>
  );
};

export default HomePage;