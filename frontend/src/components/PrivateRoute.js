import React from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Container, Row, Col } from 'react-bootstrap';

const PrivateRoute = () => {
  const { currentUser } = useAuth();

  if (!currentUser) {
    return <Navigate to="/login" replace />;
  }

  return (
    <Container className="mt-5">
      <Row className="justify-content-center">
        <Col md={8}>
          <div className="text-center">
            <h2>私有页面</h2>
            <p className="lead">这是只有已登录用户才能访问的页面</p>
            <p>欢迎您，{currentUser.username}！</p>
            <p>您的邮箱：{currentUser.email}</p>
            <div className="alert alert-success mt-4">
              <h4>🎉 认证成功</h4>
              <p>您已成功通过JWT认证，访问了受保护的资源</p>
            </div>
          </div>
        </Col>
      </Row>
    </Container>
  );
};

export default PrivateRoute;