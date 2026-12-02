import {
  BookingStatus,
  Prisma,
  PrismaClient,
} from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

type DemoReview = {
  firstName: string;
  lastName: string;
  email: string;
  rating: number;
  comment: string;
  checkIn: string;
  checkOut: string;
  reviewDate: string;
};

const reviews: DemoReview[] = [
  {
    firstName: 'Amara',
    lastName: 'Okafor',
    email: 'demo.amara@ivoanjimi.test',
    rating: 5,
    comment:
      'The apartment was spotless and very comfortable. The location was perfect for getting around Victoria Island and the host was responsive throughout our stay.',
    checkIn: '2026-01-08',
    checkOut: '2026-01-11',
    reviewDate: '2026-01-12',
  },
  {
    firstName: 'Tunde',
    lastName: 'Adebayo',
    email: 'demo.tunde@ivoanjimi.test',
    rating: 5,
    comment:
      'Great location, secure parking, and reliable power. Everything looked exactly like the photos and check-in was very easy.',
    checkIn: '2026-01-19',
    checkOut: '2026-01-22',
    reviewDate: '2026-01-23',
  },
  {
    firstName: 'Chioma',
    lastName: 'Eze',
    email: 'demo.chioma@ivoanjimi.test',
    rating: 5,
    comment:
      'Beautiful place and extremely clean. The bed was comfortable, the kitchen had everything we needed, and the host was very helpful.',
    checkIn: '2026-02-04',
    checkOut: '2026-02-07',
    reviewDate: '2026-02-08',
  },
  {
    firstName: 'David',
    lastName: 'Cole',
    email: 'demo.david@ivoanjimi.test',
    rating: 4,
    comment:
      'Very nice apartment in a convenient area. Parking was easy and the neighborhood felt secure. I would stay here again.',
    checkIn: '2026-02-18',
    checkOut: '2026-02-21',
    reviewDate: '2026-02-22',
  },
  {
    firstName: 'Zainab',
    lastName: 'Bello',
    email: 'demo.zainab@ivoanjimi.test',
    rating: 5,
    comment:
      'Loved this stay. It was clean, quiet, cozy, and close to restaurants and shops. Communication with the host was excellent.',
    checkIn: '2026-03-05',
    checkOut: '2026-03-08',
    reviewDate: '2026-03-09',
  },
  {
    firstName: 'Michael',
    lastName: 'James',
    email: 'demo.michael@ivoanjimi.test',
    rating: 5,
    comment:
      'One of the most comfortable stays I have had in Lagos. Great location, strong Wi-Fi, reliable backup power, and a very friendly host.',
    checkIn: '2026-03-20',
    checkOut: '2026-03-23',
    reviewDate: '2026-03-24',
  },
  {
    firstName: 'Ifeoma',
    lastName: 'Nwosu',
    email: 'demo.ifeoma@ivoanjimi.test',
    rating: 5,
    comment:
      'The apartment was spotless when we arrived. Check-in was smooth and the host responded quickly whenever we had a question.',
    checkIn: '2026-04-03',
    checkOut: '2026-04-06',
    reviewDate: '2026-04-07',
  },
  {
    firstName: 'Daniel',
    lastName: 'Mensah',
    email: 'demo.daniel@ivoanjimi.test',
    rating: 4,
    comment:
      'Comfortable apartment with a really good location. Parking and security were both a big plus. Overall a very good experience.',
    checkIn: '2026-04-18',
    checkOut: '2026-04-20',
    reviewDate: '2026-04-21',
  },
  {
    firstName: 'Ada',
    lastName: 'Obi',
    email: 'demo.ada@ivoanjimi.test',
    rating: 5,
    comment:
      'The space was beautiful, clean, and peaceful. I especially liked how close it was to everything while still being quiet at night.',
    checkIn: '2026-05-02',
    checkOut: '2026-05-05',
    reviewDate: '2026-05-06',
  },
  {
    firstName: 'Samuel',
    lastName: 'Williams',
    email: 'demo.samuel@ivoanjimi.test',
    rating: 5,
    comment:
      'Excellent hospitality from beginning to end. The host was friendly and responsive, and the apartment was very comfortable.',
    checkIn: '2026-05-16',
    checkOut: '2026-05-19',
    reviewDate: '2026-05-20',
  },
  {
    firstName: 'Nneka',
    lastName: 'Umeh',
    email: 'demo.nneka@ivoanjimi.test',
    rating: 5,
    comment:
      'Perfect for our weekend in Lagos. Very clean apartment, comfortable bed, good parking, and a great Victoria Island location.',
    checkIn: '2026-06-05',
    checkOut: '2026-06-08',
    reviewDate: '2026-06-09',
  },
  {
    firstName: 'Anthony',
    lastName: 'George',
    email: 'demo.anthony@ivoanjimi.test',
    rating: 4,
    comment:
      'Good stay overall. The location was excellent and the apartment was spacious and comfortable. The host was quick to help when needed.',
    checkIn: '2026-06-20',
    checkOut: '2026-06-23',
    reviewDate: '2026-06-24',
  },
  {
    firstName: 'Temi',
    lastName: 'Lawal',
    email: 'demo.temi@ivoanjimi.test',
    rating: 5,
    comment:
      'Everything was clean and well organized. We really appreciated the backup power and secure parking. Would definitely book again.',
    checkIn: '2026-07-09',
    checkOut: '2026-07-12',
    reviewDate: '2026-07-13',
  },
  {
    firstName: 'Grace',
    lastName: 'Okoro',
    email: 'demo.grace@ivoanjimi.test',
    rating: 5,
    comment:
      'Amazing stay. The home felt cozy, the area was convenient, and our host was incredibly welcoming and responsive.',
    checkIn: '2026-08-01',
    checkOut: '2026-08-04',
    reviewDate: '2026-08-05',
  },
  {
    firstName: 'Kevin',
    lastName: 'Martins',
    email: 'demo.kevin@ivoanjimi.test',
    rating: 5,
    comment:
      'Really enjoyed the apartment. Great location near restaurants, clean rooms, comfortable furniture, fast Wi-Fi, and easy parking.',
    checkIn: '2026-09-04',
    checkOut: '2026-09-07',
    reviewDate: '2026-09-08',
  },
];

async function main() {
  console.log('Seeding Ivoanjimi demo reviews...');

  const property = await prisma.property.findFirst({
    where: {
      title: {
        contains: 'Luxury Apartment in Victoria Island',
        mode: 'insensitive',
      },
    },
  });

  if (!property) {
    throw new Error(
      'Victoria Island demo property was not found.',
    );
  }

  console.log(
    `Found property: ${property.title} (${property.id})`,
  );

  const passwordHash = await bcrypt.hash(
    'DemoGuest123!',
    10,
  );

  const nightlyRate = new Prisma.Decimal(
    property.pricePerNight,
  );

  for (const demo of reviews) {
    const user = await prisma.user.upsert({
      where: {
        email: demo.email,
      },
      update: {
        firstName: demo.firstName,
        lastName: demo.lastName,
      },
      create: {
        firstName: demo.firstName,
        lastName: demo.lastName,
        email: demo.email,
        passwordHash,
        isVerified: true,
      },
    });

    const checkIn = new Date(
      `${demo.checkIn}T00:00:00.000Z`,
    );

    const checkOut = new Date(
      `${demo.checkOut}T00:00:00.000Z`,
    );

    const nights = Math.round(
      (checkOut.getTime() - checkIn.getTime()) /
        (1000 * 60 * 60 * 24),
    );

    const subtotal = nightlyRate.mul(nights);
    const serviceFee = subtotal.mul(
      new Prisma.Decimal('0.10'),
    );
    const total = subtotal.add(serviceFee);

    let booking = await prisma.booking.findFirst({
      where: {
        propertyId: property.id,
        guestId: user.id,
        checkIn,
        checkOut,
      },
    });

    if (!booking) {
      booking = await prisma.booking.create({
        data: {
          propertyId: property.id,
          guestId: user.id,
          checkIn,
          checkOut,
          guestCount: 2,
          nightlyRate,
          subtotal,
          serviceFee,
          total,
          currency: 'NGN',
          status: BookingStatus.COMPLETED,
        },
      });
    } else if (
      booking.status !== BookingStatus.COMPLETED
    ) {
      booking = await prisma.booking.update({
        where: {
          id: booking.id,
        },
        data: {
          status: BookingStatus.COMPLETED,
        },
      });
    }

    const reviewDate = new Date(
      `${demo.reviewDate}T12:00:00.000Z`,
    );

    await prisma.review.upsert({
      where: {
        bookingId: booking.id,
      },
      update: {
        rating: demo.rating,
        comment: demo.comment,
        createdAt: reviewDate,
      },
      create: {
        bookingId: booking.id,
        propertyId: property.id,
        userId: user.id,
        rating: demo.rating,
        comment: demo.comment,
        createdAt: reviewDate,
      },
    });

    console.log(
      `✓ ${demo.firstName} ${demo.lastName} — ${demo.rating} stars`,
    );
  }

  const summary = await prisma.review.aggregate({
    where: {
      propertyId: property.id,
    },
    _avg: {
      rating: true,
    },
    _count: {
      rating: true,
    },
  });

  console.log('');
  console.log('Demo review seed complete.');
  console.log(
    `Reviews: ${summary._count.rating}`,
  );
  console.log(
    `Average: ${
      summary._avg.rating?.toFixed(2) ?? '0.00'
    }`,
  );
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });