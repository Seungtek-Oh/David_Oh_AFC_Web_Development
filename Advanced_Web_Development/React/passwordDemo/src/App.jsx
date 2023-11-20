import React, { useState } from 'react';

// let App = () => {
//   const [username, setUsername] = useState('');
//   const [password, setPassword] = useState('');
//   const [showPassword, setShowPassword] = useState(false);

//   const handleUsernameChange = (event) => {
//     setUsername(event.target.value);
//   };

//   const handlePasswordChange = (event) => {
//     setPassword(event.target.value);
//   };

//   const togglePasswordVisibility = () => {
//     setShowPassword(!showPassword);
//   };

//   const handleSubmit = (event) => {
//     event.preventDefault();
//     console.log('Submitted:', { username, password });
//     // Here you can add the logic for form submission
//   };

//   return (
//     <form onSubmit={handleSubmit}>
//       <div>
//         <label>
//           Username:
//           <input
//             type="text"
//             value={username}
//             onChange={handleUsernameChange}
//           />
//         </label>
//       </div>
//       <div>
//         <label>
//           Password:
//           <input
//             type={showPassword ? 'text' : 'password'}
//             value={password}
//             onChange={handlePasswordChange}
//           />
//         </label>
//         <button type="button" onClick={togglePasswordVisibility}>
//           {showPassword ? 'Hide' : 'Show'} Password
//         </button>
//       </div>
//       <div>
//         <button type="submit">Login</button>
//       </div>
//     </form>
//   );
// }

const App = () => {
  const [showPassword, setShowPassword] = useState(false);

  const handleChange = () => {
    setShowPassword(!showPassword);
  };

  return (
    <>
    <h1>Login Form</h1>
    <form action="">
      <label htmlFor="doggy">
        Username:
          <input type="text" name="username" id="doggy" />
        </label>
        <br />
        <label htmlFor="kittycat">
          Password:
        <input type={showPassword ? "text" : "password"} name="password" id="kittycat" />
        </label>
        <input type="checkbox" name="" id="" onChange={handleChange} />
        Click to see Password
      </form>
    </>
  );
};

export default App;
