import 'package:calculator/button_value.dart';
import 'package:flutter/material.dart';

class CalScreen extends StatefulWidget {
  const CalScreen({super.key});

  @override
  State<CalScreen> createState() => _CalScreenState();
}

class _CalScreenState extends State<CalScreen> {
  String number1 = ""; // . 0-9
  String operand = ""; // + - * /
  String number2 = ""; // . 0-9
  String history = ""; // save the latest calculation

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            //output
            Expanded(
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      //latest calculation
                      if (history.isNotEmpty)
                        Text(
                          history,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                      //show the latest calculation result
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          "$number1$operand$number2".isEmpty
                              ? "0"
                              : "$number1$operand$number2",
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
            ),

            const SizedBox(height: 12),

            //buttons
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Wrap(
                children: Btn.buttonValues
                    .map(
                        (value) => SizedBox(
                          width: value == Btn.n0
                              ? (screenSize.width / 2)
                              : (screenSize.width / 4),
                          height: screenSize.width / 5,
                          child: buildButton(value),
                        ),
                    )
                    .toList(),
              ),
            )
          ],
        ),
      ),
    );
  }

  //===================================
  Widget buildButton(value) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Material(
        color: getBtnColor(value),
        clipBehavior: Clip.hardEdge,
        shape: OutlineInputBorder(
          borderSide: const BorderSide(
            color: Colors.white10,
          ),
          borderRadius: BorderRadius.circular(100)
        ),
        child: InkWell(
          onTap: () => tapBtn(value),
          child: Center(
            child: Text(
              value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24
              ),
            ),
          ),
        ),
      ),
    );
  }

  //===================================
  void tapBtn(String value) {
    if (value == Btn.del) {
      delete();
      return;
    }

    if (value == Btn.clr) {
      clearAll();
      return;
    }

    if (value == Btn.per) {
      convertToPercentage();
      return;
    }

    if (value == Btn.calculate) {
      calculating();
      return;
    }
    appendValue(value);
  }

  //===================================
  //delete 1 from the end
  void delete() {
    if (number2.isNotEmpty) {
      number2 = number2.substring(0, number2.length - 1);
    } else if (operand.isNotEmpty) {
      operand = "";
    } else if (number1.isNotEmpty) {
      number1 = number1.substring(0, number1.length - 1);
    }

    setState(() {});
  }

  //===================================
  //clear all output
  void clearAll() {
    setState(() {
      number1 = "";
      operand = "";
      number2 = "";
      history = "";
    });
  }

  //===================================
  //convert the output into %
  void convertToPercentage() {
    if (number1.isNotEmpty && operand.isNotEmpty && number2.isNotEmpty) {
      calculating();
    }

    if (operand.isNotEmpty) {
      return;
    }

    final number = double.parse(number1);

    setState(() {
      number1 = "${(number / 100)}";
      operand = "";
      number2 = "";
    });
  }

  //===================================
  //calculate the result
  void calculating() {
    if (number1.isEmpty) return;
    if (operand.isEmpty) return;
    if (number2.isEmpty) return;

    double num1 = double.parse(number1);
    double num2 = double.parse(number2);

    var result = 0.0;
    switch (operand) {
      case Btn.add:
        result = num1 + num2;
        break;
      case Btn.subtract:
        result = num1 - num2;
        break;
      case Btn.multiply:
        result = num1 * num2;
        break;
      case Btn.divide:
        result = num1 / num2;
        break;
      default:
    }

    setState(() {
      history = "$number1 $operand $number2";
      number1 = "$result";

      if (number1.endsWith(".0")) {
        number1 = number1.substring(0, number1.length - 2);
      }

      operand = "";
      number2 = "";
    });
  }

  //===================================
  //append value to the end
  void appendValue(String value) {
    //if is operand and not dot
    if (value != Btn.dot && int.tryParse(value) == null) {
      if (operand.isNotEmpty && number2.isNotEmpty) {
        calculating();
      }
      operand = value;
    }

    //assign value to number1 variable
    else if (number1.isEmpty || operand.isEmpty) {
      //check if value is dot
      if (value == Btn.dot && number1.contains(Btn.dot))
        return;
      if (value == Btn.dot && number1.isEmpty || number1 == Btn.n0) {
        value = "0.";
      }

      number1 += value;
    }

    //assign value to number2 variable
    else if (number2.isEmpty || operand.isNotEmpty) {
      if (value == Btn.dot && number2.contains(Btn.dot))
        return;
      if (value == Btn.dot && number2.isEmpty || number2 == Btn.n0) {
        value = "0.";
      }

      number2 += value;
    }

    setState(() {});
  }

  //===================================
  Color getBtnColor(value) {
    return [Btn.del, Btn.clr].contains(value)
      ? Colors.orange
      : [Btn.per, Btn.multiply, Btn.add, Btn.subtract, Btn.divide, Btn.calculate].contains(value)
      ? Colors.blueGrey
      : Colors.black87;
  }
}
