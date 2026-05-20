package com.exam.carecommerce.config;

import com.exam.carecommerce.model.Car;
import com.exam.carecommerce.model.CarImage;
import com.exam.carecommerce.model.User;
import com.exam.carecommerce.repository.CarImageRepository;
import com.exam.carecommerce.repository.CarRepository;
import com.exam.carecommerce.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.Arrays;

@Component
public class DataLoader implements CommandLineRunner {

    private final UserRepository userRepository;
    private final CarRepository carRepository;
    private final CarImageRepository carImageRepository;

    public DataLoader(
            UserRepository userRepository,
            CarRepository carRepository,
            CarImageRepository carImageRepository) {
        this.userRepository = userRepository;
        this.carRepository = carRepository;
        this.carImageRepository = carImageRepository;
    }

    @Override
    public void run(String... args) throws Exception {
        if (userRepository.count() == 0) {
            // 1. Seed Users
            User admin = new User();
            admin.setUsername("admin");
            admin.setEmail("admin@carecommerce.com");
            admin.setPassword("admin123");
            admin.setPasswordHash("admin123_hash");
            admin.setFullName("System Admin");
            admin.setRole("ADMIN");
            admin.setFcmToken("dummy_admin_fcm_token");
            admin = userRepository.save(admin);

            User customer = new User();
            customer.setUsername("john_doe");
            customer.setEmail("john@gmail.com");
            customer.setPassword("password123");
            customer.setPasswordHash("password123_hash");
            customer.setFullName("John Doe");
            customer.setRole("CLIENT");
            customer.setFcmToken("dummy_customer_fcm_token");
            userRepository.save(customer);

            // 2. Seed Cars
            Car tesla = new Car();
            tesla.setBrand("Tesla");
            tesla.setModel("Model S Plaid");
            tesla.setYear(2023);
            tesla.setPrice(89990.00);
            tesla.setDescription("The Model S Plaid has the quickest acceleration of any vehicle in production. Updated battery architecture enables back-to-back track runs without performance degradation.");
            tesla.setHorsepower(1020);
            tesla.setFuelType("Electric");
            tesla.setCategory("Sedan");
            tesla.setUser(admin);
            tesla = carRepository.save(tesla);

            Car porsche = new Car();
            porsche.setBrand("Porsche");
            porsche.setModel("911 GT3");
            porsche.setYear(2022);
            porsche.setPrice(169700.00);
            porsche.setDescription("Born in Flacht: The 911 GT3 is designed to deliver pure motorsport thrills on the track and everyday usability on the road.");
            porsche.setHorsepower(502);
            porsche.setFuelType("Gasoline");
            porsche.setCategory("Sport");
            porsche.setUser(admin);
            porsche = carRepository.save(porsche);

            Car audi = new Car();
            audi.setBrand("Audi");
            audi.setModel("RS e-tron GT");
            audi.setYear(2023);
            audi.setPrice(104900.00);
            audi.setDescription("Electric performance in its most beautiful form. Featuring progressive design, powerful charging capability, and dynamic handling.");
            audi.setHorsepower(637);
            audi.setFuelType("Electric");
            audi.setCategory("Sport");
            audi.setUser(admin);
            audi = carRepository.save(audi);

            Car bmw = new Car();
            bmw.setBrand("BMW");
            bmw.setModel("M4 Competition");
            bmw.setYear(2023);
            bmw.setPrice(78600.00);
            bmw.setDescription("The BMW M4 Competition Coupe models combine athletic aesthetic with classic M driving dynamics for an exhilarating experience.");
            bmw.setHorsepower(503);
            bmw.setFuelType("Gasoline");
            bmw.setCategory("Sport");
            bmw.setUser(admin);
            bmw = carRepository.save(bmw);

            Car mercedes = new Car();
            mercedes.setBrand("Mercedes-AMG");
            mercedes.setModel("GT Coupe");
            mercedes.setYear(2022);
            mercedes.setPrice(118600.00);
            mercedes.setDescription("Handcrafted AMG 4.0L V8 Biturbo engine delivers breathtaking acceleration and an unmistakable signature engine sound.");
            mercedes.setHorsepower(523);
            mercedes.setFuelType("Gasoline");
            mercedes.setCategory("Sport");
            mercedes.setUser(admin);
            mercedes = carRepository.save(mercedes);

            Car ford = new Car();
            ford.setBrand("Ford");
            ford.setModel("F-150 Raptor");
            ford.setYear(2021);
            ford.setPrice(69500.00);
            ford.setDescription("High-performance off-road pickup truck. Built to tackle rugged terrains with a twin-turbo EcoBoost V6 engine and massive Fox Live Valve shocks.");
            ford.setHorsepower(450);
            ford.setFuelType("Gasoline");
            ford.setCarCondition("USED");
            ford.setKilometrage(28000);
            ford.setMaxSpeed(180);
            ford.setTransmission("Automatic");
            ford.setCategory("Pickup");
            ford.setUser(admin);
            ford = carRepository.save(ford);

            Car defender = new Car();
            defender.setBrand("Land Rover");
            defender.setModel("Defender 110");
            defender.setYear(2022);
            defender.setPrice(74900.00);
            defender.setDescription("Capable of great things. The Defender is an icon, representing durability, rugged luxury, and unmatched off-road competence.");
            defender.setHorsepower(395);
            defender.setFuelType("Gasoline");
            defender.setCarCondition("USED");
            defender.setKilometrage(15000);
            defender.setMaxSpeed(190);
            defender.setTransmission("Automatic");
            defender.setCategory("SUV");
            defender.setUser(admin);
            defender = carRepository.save(defender);

            Car rivian = new Car();
            rivian.setBrand("Rivian");
            rivian.setModel("R1T");
            rivian.setYear(2023);
            rivian.setPrice(81000.00);
            rivian.setDescription("Electric Adventure Vehicle. The R1T combines off-road utility with supercar acceleration and advanced safety technology.");
            rivian.setHorsepower(835);
            rivian.setFuelType("Electric");
            rivian.setCarCondition("NEW");
            rivian.setKilometrage(0);
            rivian.setMaxSpeed(200);
            rivian.setTransmission("Automatic");
            rivian.setCategory("Pickup");
            rivian.setUser(admin);
            rivian = carRepository.save(rivian);

            Car sclass = new Car();
            sclass.setBrand("Mercedes-Benz");
            sclass.setModel("S-Class S 580");
            sclass.setYear(2023);
            sclass.setPrice(124000.00);
            sclass.setDescription("The pinnacle of luxury sedans. Offers state-of-the-art technological innovation, unparalleled passenger comfort, and a serene hybrid drive.");
            sclass.setHorsepower(496);
            sclass.setFuelType("Hybrid");
            sclass.setCarCondition("NEW");
            sclass.setKilometrage(0);
            sclass.setMaxSpeed(250);
            sclass.setTransmission("Automatic");
            sclass.setCategory("Sedan");
            sclass.setUser(admin);
            sclass = carRepository.save(sclass);

            Car ferrari = new Car();
            ferrari.setBrand("Ferrari");
            ferrari.setModel("SF90 Stradale");
            ferrari.setYear(2023);
            ferrari.setPrice(524000.00);
            ferrari.setDescription("A paradigm shift. Ferrari's first production Plug-in Hybrid vehicle combines a twin-turbo V8 with three electric motors to deliver nearly 1000 horsepower.");
            ferrari.setHorsepower(986);
            ferrari.setFuelType("Hybrid");
            ferrari.setCarCondition("NEW");
            ferrari.setKilometrage(0);
            ferrari.setMaxSpeed(340);
            ferrari.setTransmission("Automatic");
            ferrari.setCategory("Sport");
            ferrari.setUser(admin);
            ferrari = carRepository.save(ferrari);

            Car mustang = new Car();
            mustang.setBrand("Ford");
            mustang.setModel("Mustang Shelby GT500");
            mustang.setYear(2020);
            mustang.setPrice(72000.00);
            mustang.setDescription("Supercharged muscle car. Under the hood, a 5.2-liter supercharged V8 delivers an astonishing 760 horsepower.");
            mustang.setHorsepower(760);
            mustang.setFuelType("Gasoline");
            mustang.setCarCondition("USED");
            mustang.setKilometrage(18000);
            mustang.setMaxSpeed(290);
            mustang.setTransmission("Automatic");
            mustang.setCategory("Muscle");
            mustang.setUser(admin);
            mustang = carRepository.save(mustang);

            // 3. Seed Car Images
            seedCarImages(tesla, 
                "https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1563720223185-11003d516935?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(porsche, 
                "https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1614162692292-7ac56d7f7f1e?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(audi, 
                "https://images.unsplash.com/photo-1603584173870-7f23fdae1b7a?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1617650728468-8581e439c864?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(bmw, 
                "https://images.unsplash.com/photo-1555215695-3004980ad54e?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1607853202273-797f1c22a38e?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(mercedes, 
                "https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1525609004556-c46c7d6cf0a3?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(ford,
                "https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(defender,
                "https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1606016159991-dfe4f2746ad5?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(rivian,
                "https://images.unsplash.com/photo-1669018449767-f40b2f56e527?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1669018450148-beea55333f23?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(sclass,
                "https://images.unsplash.com/photo-1618843479619-f13505bc347a?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1617531653332-bd46c24f2068?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(ferrari,
                "https://images.unsplash.com/photo-1583121274602-3e2820c69888?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80"
            );
            seedCarImages(mustang,
                "https://images.unsplash.com/photo-1611245459325-22ab934418f4?auto=format&fit=crop&w=800&q=80",
                "https://images.unsplash.com/photo-1584345604476-8ec5e12e42dd?auto=format&fit=crop&w=800&q=80"
            );

            System.out.println(">>> Car E-Commerce Database seeded successfully with premium cars!");
        }
    }

    private void seedCarImages(Car car, String... urls) {
        Arrays.stream(urls).forEach(url -> {
            CarImage image = new CarImage();
            image.setCar(car);
            image.setImageUrl(url);
            carImageRepository.save(image);
        });
    }
}
