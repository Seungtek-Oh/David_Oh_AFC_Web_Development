import { useForm } from "react-hook-form";
import { object, number, string } from "yup";
import { yupResolver } from "@hookform/resolvers/yup";

const App = () => {
  const onSubmit = (data) => {
    console.log(data);
    reset();
  };

  const userSchema = object({
    fname: string()
      .max(20, "Cannot be more than 20 characters in length")
      .required("This field is required"),
    lname: string()
      .min(1, "Must have at least 1 character in length")
      .max(5, "Cannot be less than 5 characters in length"),
    age: number()
      .positive("Must be a positive number")
      .lessThan(100, "Must be less than 100."),
    email: string()
      .email("Must be correct email format.")
      .required("Email is required"),
    password: string()
      .min(9, "Must be greater than 8 characters")
      .max(11, "Too many characters")
  });

  const { 
    register, 
    handleSubmit, 
    setValue, 
    reset, 
    formState: {errors},
 } = useForm({
    resolver: yupResolver(userSchema),
  });

  const handleChange = (event) => {
    // console.log(`${event.target.name}: ${event.target.value}`);
    setValue(event.target.name, event.target.value);
  };

  return (
    <>
      <form onSubmit={handleSubmit(onSubmit)}>
        <label>
          First Name:
          <input
            type="text"
            {...register("fname")}
            id=""
            onChange={handleChange}
          />
          {errors.fname && <span>{errors.fname.message}</span>}
        </label>
        <br />
        <label>
          Last Name:
          <input
            type="text"
            {...register("lname")}
            id=""
            onChange={handleChange}
          />
          {errors.lname && <span>{errors.lname.message}</span>}
        </label>
        <br />
        <label>
          Age:
          <input
            type="number"
            {...register("age")}
            id=""
            onChange={handleChange}
          />
          {errors.age && <span>{errors.age.message}</span>}
        </label>
        <br />
        <label>
          Email Address:
          <input
            type="email"
            {...register("email")}
            id=""
            onChange={handleChange}
          />
          {errors.email && <span>{errors.email.message}</span>}
        </label>
        <br />
        <label>
          Password:
          <input
            type="password"
            {...register("pw")}
            id=""
            onChange={handleChange}
          />
          {errors.pw && <span>{errors.pw.message}</span>}
        </label>
        <br />
        <button type="submit">Submit</button>
      </form>
    </>
  );
};

export default App;
