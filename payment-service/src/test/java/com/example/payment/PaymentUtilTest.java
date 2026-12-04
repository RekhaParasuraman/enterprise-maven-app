package com.example.payment;

import com.example.common.PaymentUtil;
import org.junit.Test;

import static org.junit.Assert.assertEquals;

public class PaymentUtilTest {

    @Test
    public void shouldReturnSuccessfulPaymentStatus() {

        PaymentUtil paymentUtil = new PaymentUtil();

        assertEquals(
            "Payment successful",
            paymentUtil.getPaymentStatus()
        );
    }
}
