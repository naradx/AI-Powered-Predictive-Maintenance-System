import random
import pandas as pd


class VirtualSensor:

    def __init__(self):

        self.air_temp = 25.0
        self.process_temp = 35.0
        self.rpm = 1500
        self.torque = 40.0
        self.tool_wear = 0

        self.machine_state = "NORMAL"
        self.running_time = 0

    # -------------------------------------------------------

    def update_machine_state(self):

        cycle = self.running_time % 180

        if cycle < 60:
            self.machine_state = "NORMAL"

        elif cycle < 100:
            self.machine_state = "HEAVY_LOAD"

        elif cycle < 140:
            self.machine_state = "OVERHEATING"

        else:
            self.machine_state = "COOLING"

    # -------------------------------------------------------

    def simulate_sensors(self):

        if self.machine_state == "NORMAL":

            self.air_temp += random.uniform(-0.1, 0.1)
            self.process_temp += random.uniform(-0.2, 0.2)
            self.rpm += random.randint(-10, 10)
            self.torque += random.uniform(-0.3, 0.3)

        elif self.machine_state == "HEAVY_LOAD":

            self.air_temp += random.uniform(0.05, 0.2)
            self.process_temp += random.uniform(0.2, 0.5)
            self.rpm += random.randint(5, 20)
            self.torque += random.uniform(0.5, 1.2)

        elif self.machine_state == "OVERHEATING":

            self.air_temp += random.uniform(0.2, 0.4)
            self.process_temp += random.uniform(0.6, 1.0)
            self.rpm += random.randint(-15, 15)
            self.torque += random.uniform(-0.3, 0.3)

        elif self.machine_state == "COOLING":

            self.air_temp -= random.uniform(0.1, 0.3)
            self.process_temp -= random.uniform(0.3, 0.8)
            self.rpm += random.randint(-8, 8)
            self.torque -= random.uniform(0.2, 0.6)

        if self.machine_state == "HEAVY_LOAD":
            self.tool_wear += random.randint(2, 4)
        else:
            self.tool_wear += random.randint(0, 2)

        self.air_temp = max(20, min(40, self.air_temp))
        self.process_temp = max(30, min(60, self.process_temp))
        self.rpm = max(900, min(3000, self.rpm))
        self.torque = max(10, min(80, self.torque))

    # -------------------------------------------------------

    def generate_failure_flags(self):

        twf = int(self.tool_wear > 250)
        hdf = int(self.process_temp > 45)
        pwf = int(self.rpm > 2700)
        osf = int(self.torque > 65)
        rnf = int(random.random() < 0.003)

        return twf, hdf, pwf, osf, rnf

    # -------------------------------------------------------

    def calculate_health(self):

        health = 100

        health -= self.tool_wear * 0.15

        if self.process_temp > 40:
            health -= (self.process_temp - 40) * 2

        if self.torque > 55:
            health -= (self.torque - 55)

        if self.rpm > 2400:
            health -= (self.rpm - 2400) / 100

        return max(0, round(health, 1))

    # -------------------------------------------------------

    def update(self):

        self.running_time += 1

        self.update_machine_state()

        self.simulate_sensors()

        twf, hdf, pwf, osf, rnf = self.generate_failure_flags()

        health = self.calculate_health()

        sensor_data = pd.DataFrame(
            [[
                round(self.air_temp, 2),
                round(self.process_temp, 2),
                self.rpm,
                round(self.torque, 2),
                self.tool_wear,
                twf,
                hdf,
                pwf,
                osf,
                rnf
            ]],
            columns=[
                "Air_Temperature",
                "Process_Temperature",
                "RPM",
                "Torque",
                "Tool_Wear",
                "TWF",
                "HDF",
                "PWF",
                "OSF",
                "RNF"
            ]
        )

        return sensor_data, health, self.machine_state