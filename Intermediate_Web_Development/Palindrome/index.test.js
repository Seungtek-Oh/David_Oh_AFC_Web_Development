const {isPalindrome} = require("./index")

describe("Test for the Palindrome function", () => {
    test("isPalindrome function should exist", () => {
        // write our test here
        expect(isPalindrome()).toBeDefined();
    })
    test("isPalindrome takes only ONE argument", () => {
        expect(isPalindrome.length).toBe(1)
    })
})

// testing for data types
describe("Testing isPalindrome for data types", () => {
    // write tests here
    // test("Expect string arg to pass", () => {
    //     expect(isPalindrome("doggy")).toBe(true)
    // });
    test("Expect number arg to fail", () => {
        expect(isPalindrome(111)).toBe(false)
    });
    test("Expect boolean arg to fail", () => {
        expect(isPalindrome(true)).toBe(false)
    });
    test("Expect array arg to fail", () => {
        expect(isPalindrome([])).toBe(false);
    });
});

// testing for happy basic cases
describe("Testing to see if basic palindrome", () => {
    test("Expect 'bob' to pass", () => {
        expect(isPalindrome("bob")).toBe(true)
    });
    test("Expect 'racecar' to pass", () => {
        expect(isPalindrome("racecar")).toBe(true)
    });
    test("Expect 'apple' to fail", () => {
        expect(isPalindrome("apple")).toBe(false)
    });
});

// testing for outliers
describe("Testing outlier palindromes", () => {
    test(" 'Racecar' should pass", () => {
        expect(isPalindrome("Racecar")).toBe(true)
    })
    test("madam should pass", () => {
        expect(isPalindrome("madam im adam")).toBe(true)
    })
    test("Madam should pass", () => {
        expect(isPalindrome("Madam I'm adam.")).toBe(true)
    })
    test("Murder should pass", () => {
        expect(isPalindrome("Red rum, sir, is murder.")).toBe(true)
    })
})