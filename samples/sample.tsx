// TypeScript React Sample - Various syntax highlighting elements
import React, { useState } from "react";

// Type definitions
type Status = "pending" | "active" | "completed";

interface User {
  id: number;
  name: string;
  email: string;
  isActive: boolean;
}

// Constants
const API_URL = "https://api.example.com";
const MAX_RETRIES = 3;

// Function component with hooks
export const UserCard: React.FC<{ user: User }> = ({ user }) => {
  const [count, setCount] = useState(0);
  const [status, setStatus] = useState<Status>("pending");

  // Arrow function
  const handleClick = () => {
    setCount(count + 1);
    console.log(`Clicked ${count} times`);
  };

  // Template literals
  const message = `Hello, ${user.name}!`;
  const className = `card ${user.isActive ? "active" : "inactive"}`;

  return (
    <Container>
      <h2>{user.name}</h2>
      <p className="hoge">{user.email}</p>

      {/* Conditional rendering */}
      {user.isActive && <span className="badge">Active</span>}

      <button onClick={handleClick}>Count: {count}</button>

      {/* JSX comment */}
      <div>Status: {status}</div>
    </Container>
  );
};

const Container: React.FC<{ children: React.ReactNode }> = ({ children }) => (
  <div className="box">{children}</div>
);

// Async function with error handling
async function fetchUser(id: number): Promise<User | null> {
  try {
    const response = await fetch(`${API_URL}/users/${id}`);

    if (!response.ok) {
      throw new Error("Failed to fetch user");
    }

    const data: User = await response.json();
    return data;
  } catch (error) {
    console.error("Error:", error);
    return null;
  }
}

// Class component (less common)
class Counter extends React.Component<{}, { value: number }> {
  state = { value: 0 };

  increment = () => {
    this.setState({ value: this.state.value + 1 });
  };

  render() {
    return <div>Value: {this.state.value}</div>;
  }
}

// Export statements
export default UserCard;
export { fetchUser, Counter };
