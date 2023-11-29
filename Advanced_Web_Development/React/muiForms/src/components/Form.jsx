import * as React from "react";
import Box from "@mui/material/Box";
import TextField from "@mui/material/TextField";
import Button from "@mui/material/Button";
import { useForm } from "react-hook-form";
import { object, string, number } from "yup";
import { yupResolver } from "@hookform/resolvers/yup";
import axios from "axios";

export default function Form() {
  const userSchema = object({
    fname: string().required("Must have a First Name"),
  });

  // create an instance of useForm
  const {
    register,
    handleSubmit,
    setValue,
    reset,
    formState: { errors },
  } = useForm({ resolver: yupResolver(userSchema) });

  const handleChange = (e) => {
    setValue(e.target.name, e.target.value);
  };

  const onSubmit = (data) => {
    // send the data to backend
    const endpoint = "http:/localhost:3000";
    const JSON_data = JSON.stringify(data);
    console.log(JSON_data);
    // axios
    //   .post(endpoint, data)
    reset();
  };

  return (
    <Box
      component="form"
      sx={{
        "& > :not(style)": { m: 1, width: "25ch" },
      }}
      noValidate
      autoComplete="off"
      onSubmit={handleSubmit(onSubmit)}
    >
      <TextField
        id="outlined-basic"
        label="First Name"
        variant="outlined"
        {...register("fname")}
        onChange={handleChange}
        helperText={errors.fname && <span>{errors.fname.message}</span>}
        // helperText={<span>{errors.fname?.message}</span>}
        error={errors.fname !== undefined}
      />
      <Button type="submit" variant="contained" color="success">
        Submit
      </Button>
    </Box>
  );
}