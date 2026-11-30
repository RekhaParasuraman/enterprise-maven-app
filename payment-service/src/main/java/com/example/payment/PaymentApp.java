package com.example.payment;

import com.example.common.PaymentUtil;

public class PaymentApp {

    public static void main(String[] args) {

        PaymentUtil paymentUtil = new PaymentUtil();

        System.out.println(paymentUtil.getPaymentStatus());
    }
}
