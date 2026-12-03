## What I did

I ran best subset, forward stepwise, and backward stepwise to see which car features helped predict price and I used Halle’s data split and the same nine predictors Joey usedd and I also used the same 10 folds as his ridge and lasso models.

For each method I used the 903 training cars to pick how many terms to keep and thenn I tested the model on the other 301 cars to see how well it predicted their prices.

## My results

| Model | Terms kept | CV RMSE | Test RMSE |
|---|---:|---:|---:|
| Best subset | 6 | $621,273 | $418,727 |
| Backward stepwise | 6 | $622,105 | $418,727 |
| Forward stepwise | 12 | $622,640 | $421,612 |

## somethings i notced and did

- Best subset and backward stepwise ended up with the exact same six terms: horsepower, 0–100 km/h time, torque, capacity value, whether the car was a Porsche, and whether capacity was measured in kWh. They also gave the same predictions on the test cars, which is why their test RMSE matches

- Forward stepwise kept those six and added top speed and five more car brands and each brand counts as its own term and even with those extras its test RMSE was about $2,884 higher.

- I’d highlight that the six term model did slightly better on the test cars with half as many terms and best subset also had the lowest CV error out of my three models.

- One thing to keep in mind when writing about capacity: five hybrid cars had engine size (cc) and battery capacity (kWh) averaged together during cleaning. That makes the capacity result harder to explain.

For the group comparisonn use the test RMSE column above because all three numbers came from the same 301 test cars