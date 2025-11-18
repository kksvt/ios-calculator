//
//  ViewController.swift
//  calculator
//
//  Created by user279418 on 11/6/25.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var num2: UILabel!
    
    @IBOutlet weak var num1: UILabel!

    var instantReplace: Bool = true;

    var autoEvaluate: Bool = false;

    var freshlyEvaluated: Bool = false;

    var storedOperation: ((Double, Double) -> Double?)? = nil;

    var hiddenNumber: Double? = nil; //for old-school operation chaining

    func fixedString(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal;
        formatter.minimumFractionDigits = 0;
        formatter.usesGroupingSeparator = false;
        return formatter.string(from: NSNumber(value: value))!;
    }

    func oneArgumentOperation(f:(Double) -> Double) {
        if let number = Double(num2.text!) {
            num2.text = fixedString(f(number));
        } else {
            showAlert(title: "Invalid input",
                      message: "Couldn't parse the input to a number.");
        }
    }

    //multiple-operand operations will always call this
    //op == nil means we used "equals"
    func evaluate(numOperands: Int, op: ((Double, Double) -> Double?)?) {
        if (numOperands != 1 && op == nil) {
            autoEvaluate = true;
            if (num1.text == "" && num2.text != "" && hiddenNumber != nil) {
                //"equals" chaining
                num1.text = num2.text;
                num2.text = fixedString(hiddenNumber!);
            }
        }
        
        if (storedOperation != nil && autoEvaluate) {
            guard let number1 = Double(num1.text!),
                    let number2 = Double(num2.text!) else {
                //one or both values invalid
                showAlert(title: "Invalid input",
                message: "Couldn't parse the input to numbers.");
                return;
            }

            let result : Double? = storedOperation!(number1, number2);

            if (result == nil) {
                showAlert(title: "Invalid input",
                message: "This operation cannot be performed on these numbers.");
                return;
            }

            num2.text = fixedString(result!);
            num1.text = "";
            hiddenNumber = number2;
            if (op == nil) {
                autoEvaluate = false;
            }
            freshlyEvaluated = true;
        }

        if (num1.text == "" || freshlyEvaluated) {
            if (num2.text == "") {
                showAlert(title: "Invalid input",
                message: "No data to process.");
                return;
            }
            if (op != nil && numOperands != 1) {
                storedOperation = op;
                //shift num2 up
                num1.text = num2.text;
                instantReplace = true;
                autoEvaluate = true;
                freshlyEvaluated = false;
                hiddenNumber = nil;
            }
            //single-operand arguments are dealt within their own functions
        }
    }

    func fixedString(value: Double) -> String {
        let formatter = NumberFormatter();
        formatter.numberStyle = .decimal;
        formatter.minimumFractionDigits = 0;
        formatter.usesGroupingSeparator = false;
        return formatter.string(from: NSNumber(value: value))!;
    }
    
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message, preferredStyle: .alert);
        alert.addAction(UIAlertAction(title: "Ok", style: .default));
        self.present(alert, animated: true, completion: nil);
    }
    
    func addDigit(value: String) {
        if (num2.text == "0" ||
            num2.text == "" ||
            instantReplace) {
            num2.text = value;
            instantReplace = false;
            return;
        }
        num2.text = num2.text! + value;
        instantReplace = false;
    }

    //operation helpers
    func addNumbers(number1: Double, number2: Double) -> Double? {
        return number1 + number2;
    }

    func subtractNumbers(number1: Double, number2: Double) -> Double? {
        return number1 - number2;
    }

    func multiplyNumbers(number1: Double, number2: Double) -> Double? {
        return number1 * number2;
    }

    func divideNumbers(number1: Double, number2: Double) -> Double? {
        if (number2.isZero) {
            return nil;
        }
        return number1 / number2;
    }

    func logNumbers(arg: Double, base: Double) -> Double? {
        if (base <= 0.0 || base == 1.0) {
            return nil;
        }

        if (arg <= 0.0) {
            return nil;
        }

        return log(base) / log(arg);
    }

    func powNumbers(number1: Double, number2: Double) -> Double? {
        return pow(number1, number2);
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        num1.text = "";
        num2.text = "0";
        instantReplace = true;
    }

    @IBAction func btnEquals(_ sender: Any) {
        evaluate(numOperands: 2, op: nil);
    }
    
    @IBAction func btnLog(_ sender: Any) {
        evaluate(numOperands: 2, op: logNumbers);
    }
    
    @IBAction func btnPow(_ sender: Any) {
        evaluate(numOperands: 2, op: powNumbers);
    }
    
    @IBAction func btnPerc(_ sender: Any) {
        oneArgumentOperation { value in return value * 0.01};
    }
    
    @IBAction func btnDiv(_ sender: Any) {
        evaluate(numOperands: 2, op: divideNumbers);
    }
    
    @IBAction func btnMult(_ sender: Any) {
        evaluate(numOperands: 2, op: multiplyNumbers);
    }
    
    @IBAction func btnMinus(_ sender: Any) {
        evaluate(numOperands: 2, op: subtractNumbers);
    }
    
    @IBAction func btnPlus(_ sender: Any) {
        evaluate(numOperands: 2, op: addNumbers);
    }
    
    @IBAction func btnPlusMinus(_ sender: Any) {
        oneArgumentOperation { value in return value * -1 };
    }
    
    @IBAction func btnDot(_ sender: Any) {
        if (num2.text!.contains(".")) {
            showAlert(title: "Invalid input",
                      message: "The number already contains a decimal separator.");
            return;
        }
        if (num2.text == "") {
            addDigit(value: "0");
        }
        num2.text! += ".";
    }
    
    @IBAction func btnZero(_ sender: Any) {
        addDigit(value: "0");
    }
    
    @IBAction func btnOne(_ sender: Any) {
        addDigit(value: "1");
    }
    
    @IBAction func btnTwo(_ sender: Any) {
        addDigit(value: "2");
    }
    
    @IBAction func btnThree(_ sender: Any) {
        addDigit(value: "3");
    }
    
    @IBAction func btnFour(_ sender: Any) {
        addDigit(value: "4");
    }
    
    @IBAction func btnFive(_ sender: Any) {
        addDigit(value: "5");
    }
    
    @IBAction func btnSix(_ sender: Any) {
        addDigit(value: "6");
    }
    
    @IBAction func btnNine(_ sender: Any) {
        addDigit(value: "9");
    }
    
    @IBAction func btnEight(_ sender: Any) {
        addDigit(value: "8");
    }
    
    @IBAction func btnSeven(_ sender: Any) {
        addDigit(value: "7");
    }
    
    @IBAction func btnDel(_ sender: Any) {
        if (num2.text == "") {
            return;
        }
        num2.text!.removeLast();
    }
    
    @IBAction func btnClear(_ sender: Any) {
        storedOperation = nil;
        hiddenNumber = nil;
        instantReplace = true;
        autoEvaluate = false;
        freshlyEvaluated = false;
        num1.text = "";
        num2.text = "";
    }
}

