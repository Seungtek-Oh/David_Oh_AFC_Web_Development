'use strict';

let employees = [
    {
        fname: 'Hana',
        lname: 'Oh',
        state: 'TX',
        married: 'Yes',
    },
    {
        fname: 'John',
        lname: 'Smith',
        state: 'TX',
        married: 'Complicated',
    },
    {
        fname: 'Jane',
        lname: 'Doe',
        state: 'OK',
        married: 'No',
    }
]

const tBody = document.querySelector("tbody");
const formEmployees = document.getElementById("form-emp");
const inputData = document.getElementsByClassName("input-data");
const renderTable = function () {
    // make sure all records are erased before re-rendering records
    tBody.innerHTML = '';

    // render employees object
    tBody.insertAdjacentHTML('afterbegin', `
    ${employees.reduce((acc, e) => acc +
        `
        <tr class="emplRecord">
            <td class="col text-center border-end"><i class="fa-solid fa-trash-can" style="color: #d11f1f;"></i></td>
            <td class="col ps-2">${e.lname}</td>
            <td class="col">${e.fname}</td>
            <td class="col text-center">${e.state}</td>
            <td class="col text-center">${e.married}</td>
        </tr>`, '')}
        `
    )
}

renderTable();

formEmployees.addEventListener("submit", (e) => {
    e.preventDefault()

    let data = {}

    // if radio button is checked -> save to data.married
    //          if input type is not radio button save to the rest [key: value] pairs in data object
    Array.from(inputData).forEach((e) => {
        e.checked ? data.married = e.value : !(e.type === 'radio') ? data[e.id] = e.value : null;
    })

    // update employees object
    employees = [...employees, {
        fname: data.inputFirstName,
        lname: data.inputLastName,
        state: data.inputState,
        married: data.married
    }]

    formEmployees.reset();

    // re-render the table with the updated data
    renderTable();
})

formEmployees.addEventListener('reset', () => {
})

tBody.addEventListener('click', (event) => {
    if (event.target.classList.contains("fa-trash-can")) {
        Array.from(tBody.children).forEach((e, i) => {
            // compare target's parent node (td) with tbody child to delete by index
            if (event.target.parentNode.parentNode === e) {
                // delete element in the employees object and re-render the updated object
                employees.splice(i, 1);
                renderTable();
            }
        })
    }
})